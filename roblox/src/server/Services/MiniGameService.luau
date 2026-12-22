--!strict
-- Phase 7: mini-game queues and matches.
--
-- Token flow for one match (API v2; all on the server, clients only ask to join a queue):
--   1. Api.minigameStart: the website takes the 5-token entries from everyone who can still win something
--      and says, for the others, why they play for nothing.
--   2. The question round (every game): one or more questions from each player's own subjects; the answers give
--      each player a gear tier for this game (Config.QuestionRound / Config.Edges). Then run the game; it returns
--      the ranking. Players choose the game and the mode (one queue each).
--   3. Api.minigameFinish with the winners (the whole winning team, or the one winner; a tie for first = a draw).
--      The website shares the pot, applies the per-game and daily caps and pays out. Never boosted.
--      If the game crashed, or the server is shutting down mid-match: Api.minigameCancel (every entry back).
--   If the website can't be reached at the start, the match is played just for fun.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Rules = require(ReplicatedStorage.Shared.MiniGameRules)
local Api = require(script.Parent.Api)
local Profiles = require(script.Parent.Profiles)
local Remotes = require(script.Parent.Remotes)
local State = require(script.Parent.State)
local Common = require(script.Parent.Parent.MiniGames.Common)
local Scope = require(ReplicatedStorage.Shared.Scope)

local Catalog = require(ReplicatedStorage.Shared.MiniGameCatalog)
local GAMES: { [string]: Common.Game } = {
	falling_tiles = require(script.Parent.Parent.MiniGames.FallingTiles) :: any,
	orb_rush = require(script.Parent.Parent.MiniGames.OrbRush) :: any,
	quiz_battle = require(script.Parent.Parent.MiniGames.QuizBattle) :: any,
	obby = require(script.Parent.Parent.MiniGames.ObbyOfKnowledge) :: any,
	push_off = require(script.Parent.Parent.MiniGames.PushOff) :: any,
	duel = require(script.Parent.Parent.MiniGames.DuelArena) :: any,
}
local QuizRound = require(script.Parent.Parent.MiniGames.QuizRound)
local Questions = require(script.Parent.Parent.MiniGames.Questions)

local MiniGameService = {}

local queues: { [string]: { Player } } = {} -- Catalog.key(game, mode) -> players waiting
local countdowns: { [string]: number } = {} -- queue key -> seconds left
local inMatch: { [Player]: string } = {}
local arenaUsed: { [number]: boolean } = {}
local hubSpawn: CFrame = CFrame.new(0, 4, 0)
local openMatches: { [string]: boolean } = {} -- started on the website, not yet finished or cancelled

for _, g in Catalog.List do
	for _, mode in Config.MiniGames.ModeOrder do
		if g.modes[mode] and GAMES[g.id] then
			queues[Catalog.key(g.id, mode)] = {}
		end
	end
end

local function queueOf(player: Player): string?
	for key, list in queues do
		if table.find(list, player) then
			return key
		end
	end
	return nil
end

local function removeFromQueues(player: Player)
	for mode, list in queues do
		local i = table.find(list, player)
		if i then
			table.remove(list, i)
		end
	end
end

-- how many are waiting in each queue (the Games menu shows it)
local function waiting(): { [string]: number }
	local out: { [string]: number } = {}
	for key, list in queues do
		if #list > 0 then
			out[key] = #list
		end
	end
	return out
end

local lastWaiting: string? = nil
local function sendQueueStatus(key: string)
	local gameId, mode = Catalog.parse(key)
	local cfg = Config.MiniGames.Modes[mode :: string]
	local g = Catalog.ById[gameId :: string]
	for _, p in queues[key] do
		Remotes.fire(p, "Match", "queue", {
			key = key,
			mode = mode,
			label = g.label .. " (" .. cfg.Label .. ")",
			count = #queues[key],
			needed = cfg.MinPlayers,
			max = cfg.MaxPlayers,
			countdown = countdowns[key],
		})
		State.push(p)
	end
	-- everyone's Games menu shows how many wait in each queue (sent only when it changes: the queue countdown
	-- calls this every second)
	local w = waiting()
	local ok, text = pcall(HttpService.JSONEncode, HttpService, w)
	if not ok or text ~= lastWaiting then
		lastWaiting = if ok then text else nil
		Remotes.fireAll("Match", "waiting", w)
	end
end

local function takeArena(): number?
	for i = 1, Config.MiniGames.MaxArenas do
		if not arenaUsed[i] then
			arenaUsed[i] = true
			return i
		end
	end
	return nil
end

local function arenaOrigin(slot: number): CFrame
	return CFrame.new(3000 + slot * 400, 120, 0)
end

local function sendHome(player: Player)
	if not Common.present(player) then
		return
	end
	Common.outline(player, nil)
	Common.freeze(player, false)
	local h = Common.humanoid(player)
	if h and h.Health > 0 then
		Common.teleport(player, hubSpawn * CFrame.new(math.random(-6, 6), 0, math.random(-6, 6)))
	else
		task.spawn(function()
			player:LoadCharacterAsync()
		end)
	end
end

-- ---------------------------------------------------------------- the question round

-- Everyone answers the same number of questions (each from their own subjects) at the same time, where they
-- stand. Returns each player's gear tier (MiniGameRules.tiers). Right answers stay on the server.
local function questionRound(ctx: Common.Context, entry: Catalog.Game): { [number]: number }
	local R = Config.QuestionRound
	local players = ctx.players
	for _, p in players do
		Common.freeze(p, true)
	end
	ctx.status(if ctx.scope then "Question round: " .. Scope.label(ctx.scope :: any) .. "!" else "Question round! The most right answers, fastest, get the best gear.")
	local qs = Questions.forPlayers(players, entry.questions, ctx.scope :: any)
	local right: { [number]: number } = {}
	local ms: { [number]: number } = {}
	local answers: { [Player]: { QuizRound.Answer } } = {}
	for _, p in players do
		right[p.UserId], ms[p.UserId], answers[p] = 0, 0, {}
	end
	for i = 1, entry.questions do
		for _, p in players do
			local q = qs[p] and qs[p][i]
			if q and Common.present(p) then
				QuizRound.ask(p, q)
				ctx.sendTo(p, "quiz", Questions.card(q, i, entry.questions, R.AnswerSeconds, entry.label))
			end
		end
		local started = os.clock()
		while os.clock() - started < R.AnswerSeconds do
			local all = true
			for _, p in players do
				if qs[p] and qs[p][i] and Common.present(p) and not QuizRound.answered(p) then
					all = false
				end
			end
			if all then
				break
			end
			ctx.status(string.format("Question %d of %d: %ds", i, entry.questions, math.ceil(R.AnswerSeconds - (os.clock() - started))))
			task.wait(0.2)
		end
		for _, p in players do
			local a = QuizRound.close(p)
			if a then
				table.insert(answers[p], a)
				local ok = a.choice == a.question.correct
				if ok then
					right[p.UserId] += 1
				end
				ms[p.UserId] += if a.choice ~= nil and a.ms then a.ms else R.AnswerSeconds * 1000
				ctx.sendTo(p, "quizResult", { id = a.question.id, right = ok, correct = a.question.correct, explanation = a.question.explanation, total = right[p.UserId] })
			else
				ms[p.UserId] += R.AnswerSeconds * 1000
			end
		end
		task.wait(R.ShowAnswerSeconds)
	end

	-- the answers go to the website in the background (XP for right ones, the mistakes tab); general ones don't
	Questions.report(ctx.matchId, answers, Catalog.siteGame(entry.id))

	local results: { Rules.RoundResult } = {}
	for _, p in players do
		table.insert(results, { id = p.UserId, right = right[p.UserId], ms = ms[p.UserId] })
	end
	local tiers = Rules.tiers(results, entry.questions)
	for _, p in players do
		local tier = tiers[p.UserId] or 1
		ctx.sendTo(p, "edge", {
			tier = tier,
			right = right[p.UserId],
			of = entry.questions,
			gear = (Config.Edges[entry.edges][tier] :: { [string]: any }).Name,
			text = entry.edgeText[tier],
			headline = if tier == 3 then "FASTEST RIGHT ANSWER!" elseif tier == 2 then "RIGHT ANSWER" else "NORMAL GEAR",
		})
	end
	return tiers
end

-- ---------------------------------------------------------------- one match

-- scope (optional): the questions' subjects / chapters, from the 1v1 pad (DuelPadService)
local function runMatch(gameId: string, mode: string, players: { Player }, scope: Scope.Scope?)
	local cfg = Config.MiniGames.Modes[mode]
	local entry = Catalog.ById[gameId]
	local matchId = string.lower(string.sub(string.gsub(HttpService:GenerateGUID(false), "-", ""), 1, 16))
	local slot: number? = takeArena()
	while not slot do
		for _, p in players do
			Remotes.fire(p, "Match", "status", { text = "Waiting for a free arena..." })
		end
		task.wait(2)
		slot = takeArena()
	end
	for _, p in players do
		inMatch[p] = matchId
		p:SetAttribute("InMatch", true)
		State.push(p)
	end

	-- teams
	local teams: { [number]: number }? = nil
	if cfg.Teams then
		local ids = {}
		for _, p in players do
			table.insert(ids, p.UserId)
		end
		for i = #ids, 2, -1 do
			local j = math.random(1, i)
			ids[i], ids[j] = ids[j], ids[i]
		end
		teams = Rules.splitTeams(ids)
	end

	-- 1. entries: the website decides who plays for tokens
	local byId: { [number]: Player } = {}
	local list = {}
	for _, p in players do
		byId[p.UserId] = p
		table.insert(list, { userId = p.UserId, team = teams and teams[p.UserId] or nil })
	end
	local paid: { [number]: boolean } = {}
	local reasons: { [number]: string } = {}
	local pot = 0
	local rStart, started = Api.minigameStart(matchId, mode, list, Catalog.siteGame(gameId))
	if rStart.ok and started then
		openMatches[matchId] = true
		pot = started.pot
		for id, mp in started.players do
			if mp.forTokens then
				paid[id] = true
			else
				reasons[id] = Rules.reasonText(mp.reason) or "This one is just for fun"
			end
			local p = byId[id]
			if p and mp.tokens then
				Profiles.get(p).balance.tokens = mp.tokens
				Profiles.changed(p)
			end
		end
	else
		warn("[MiniGames] minigame_start failed: " .. tostring(rStart.code or rStart.error))
		for _, p in players do
			reasons[p.UserId] = "Couldn't reach the website, so this one is just for fun"
		end
	end

	local chosen: Common.Game = GAMES[gameId]

	for _, p in players do
		Remotes.fire(p, "Match", "start", {
			matchId = matchId,
			mode = mode,
			modeLabel = cfg.Label,
			game = entry.label,
			blurb = entry.blurb,
			paid = paid[p.UserId] == true,
			reason = reasons[p.UserId],
			entry = Config.MiniGames.EntryTokens,
			pot = pot,
			team = teams and teams[p.UserId] or nil,
			scope = if scope then Scope.label(scope) else nil,
		})
	end
	task.wait(2.5)

	-- 4. play
	local lastStatus: string? = nil
	local ctx: Common.Context = {
		matchId = matchId,
		mode = mode,
		origin = arenaOrigin(slot :: number),
		players = players,
		teams = teams,
		handicap = Rules.handicap(teams),
		tiers = {},
		scope = scope :: any,
		status = function(text)
			-- the games set it every loop (a few times a second); only a new text is sent
			if text == lastStatus then
				return
			end
			lastStatus = text
			for _, p in players do
				if Common.present(p) then
					Remotes.fire(p, "Match", "status", { text = text })
				end
			end
		end,
		send = function(kind, data)
			for _, p in players do
				if Common.present(p) then
					Remotes.fire(p, "Match", kind, data)
				end
			end
		end,
		sendTo = function(p, kind, data)
			if Common.present(p) then
				Remotes.fire(p, "Match", kind, data)
			end
		end,
		toast = function(p, text)
			if Common.present(p) then
				Remotes.toast(p, text, "info")
			end
		end,
		out = function(p)
			if Common.present(p) then
				Remotes.fire(p, "Match", "out", {})
				task.delay(1.5, sendHome, p)
			end
		end,
	}
	local okRound, tiers = pcall(questionRound, ctx, entry)
	if okRound then
		ctx.tiers = tiers
	else
		warn("[MiniGames] question round failed: " .. tostring(tiers))
	end
	local okRun, result = pcall(chosen.run, ctx)
	local ranking: { { number } } = if okRun then result :: any else {}
	if not okRun then
		warn("[MiniGames] " .. chosen.name .. " crashed: " .. tostring(result))
	end
	-- anyone the game forgot ranks last
	local ranked: { [number]: boolean } = {}
	for _, g in ranking do
		for _, id in g do
			ranked[id] = true
		end
	end
	local missing = {}
	for _, p in players do
		if not ranked[p.UserId] then
			table.insert(missing, p.UserId)
		end
	end
	if #missing > 0 and #ranking > 0 then
		table.insert(ranking, missing)
	end

	-- 3. pay out (the website does the maths; never boosted)
	local winners = Rules.winners(ranking, teams)
	local final = nil
	if openMatches[matchId] then
		local r, m
		if okRun then
			r, m = Api.minigameFinish(matchId, winners)
		else
			r, m = Api.minigameCancel(matchId)
		end
		if r.ok then
			openMatches[matchId] = nil
			final = m
		else
			-- left open: the website cancels and refunds it by itself after 2 hours
			warn("[MiniGames] finishing " .. matchId .. " failed: " .. tostring(r.code or r.error))
		end
	end

	-- tell everyone how it went
	local placeOf: { [number]: number } = {}
	local place = 1
	for _, g in ranking do
		for _, id in g do
			placeOf[id] = place
		end
		place += #g
	end
	local names = {}
	for _, g in ranking do
		local row = {}
		for _, id in g do
			local p = byId[id]
			table.insert(row, if p then p.DisplayName else tostring(id))
		end
		table.insert(names, row)
	end
	for _, p in players do
		local id = p.UserId
		local mp = final and final.players[id]
		if mp and mp.tokens then
			Profiles.get(p).balance.tokens = mp.tokens
			Profiles.changed(p)
		end
		if Common.present(p) then
			Remotes.fire(p, "Match", "end", {
				game = entry.label,
				place = placeOf[id],
				players = #players,
				paid = paid[id] == true,
				tokens = if mp then math.max(0, mp.payout) else 0,
				refund = if mp then mp.refund else 0,
				ranking = names,
				reason = if paid[id] and not final then "The result couldn't be saved yet; if it isn't, your entry comes back within 2 hours" else reasons[id],
			})
		end
	end

	task.wait(3)
	for _, p in players do
		inMatch[p] = nil
		if Common.present(p) then
			p:SetAttribute("InMatch", nil)
			sendHome(p)
			State.push(p)
		end
	end
	arenaUsed[slot :: number] = nil
end

-- ---------------------------------------------------------------- queues

local function startCountdown(key: string)
	if countdowns[key] then
		return
	end
	local gameId, mode = Catalog.parse(key)
	local cfg = Config.MiniGames.Modes[mode :: string]
	countdowns[key] = Config.MiniGames.QueueCountdown
	task.spawn(function()
		while countdowns[key] and countdowns[key] > 0 do
			if #queues[key] < cfg.MinPlayers then
				countdowns[key] = nil
				sendQueueStatus(key)
				return
			end
			if #queues[key] >= cfg.MaxPlayers then
				break
			end
			sendQueueStatus(key)
			task.wait(1)
			if countdowns[key] then
				countdowns[key] -= 1
			end
		end
		countdowns[key] = nil
		if #queues[key] < cfg.MinPlayers then
			sendQueueStatus(key)
			return
		end
		local count = math.min(#queues[key], cfg.MaxPlayers)
		local players: { Player } = {}
		for _ = 1, count do
			table.insert(players, table.remove(queues[key], 1) :: Player)
		end
		task.spawn(runMatch, gameId :: string, mode :: string, players, nil)
		sendQueueStatus(key)
		if #queues[key] >= cfg.MinPlayers then
			startCountdown(key)
		end
	end)
end

-- set by DuelPadService: is this player waiting on the 1v1 pad?
MiniGameService.onPad = nil :: ((Player) -> boolean)?

function MiniGameService.inMatch(player: Player): boolean
	return inMatch[player] ~= nil
end

-- in a match, waiting in a queue or on the 1v1 pad (the hub's live quiz leaves them out)
function MiniGameService.busy(player: Player): boolean
	return inMatch[player] ~= nil or queueOf(player) ~= nil or (MiniGameService.onPad ~= nil and MiniGameService.onPad(player))
		or player:GetAttribute("Studying") == true -- answering questions at their study desk
end

-- start a match for players chosen elsewhere (the 1v1 pad), with a scope for its questions
function MiniGameService.runMatch(gameId: string, mode: string, players: { Player }, scope: Scope.Scope?)
	for _, p in players do
		if queueOf(p) then
			MiniGameService.leave(p)
		end
	end
	runMatch(gameId, mode, players, scope)
end

function MiniGameService.join(player: Player, gameId: any, mode: any): (boolean, string)
	if not Catalog.valid(gameId, mode) then
		return false, "Pick a game and a mode."
	end
	if MiniGameService.onPad and MiniGameService.onPad(player) then
		return false, "You're waiting on the 1v1 pad. Step off it first."
	end
	local key = Catalog.key(gameId, mode)
	if not queues[key] then
		return false, "That game isn't open yet."
	end
	if inMatch[player] then
		return false, "You're already in a match."
	end
	if player:GetAttribute("InLiveQuiz") then
		return false, "The live quiz is on. Join a game when it's over."
	end
	if player:GetAttribute("Studying") then
		return false, "Finish your study questions first."
	end
	if queueOf(player) == key then
		return true, "You're already in this queue."
	end
	local old = queueOf(player)
	removeFromQueues(player)
	if old then
		sendQueueStatus(old)
	end
	table.insert(queues[key], player)
	sendQueueStatus(key)
	local cfg = Config.MiniGames.Modes[mode]
	if #queues[key] >= cfg.MinPlayers then
		startCountdown(key)
	end
	return true, string.format("Joined the %s %s queue.", Catalog.ById[gameId].label, cfg.Label)
end

function MiniGameService.leave(player: Player)
	local key = queueOf(player)
	removeFromQueues(player)
	Remotes.fire(player, "Match", "left", {})
	if key then
		sendQueueStatus(key)
	end
	State.push(player)
end

function MiniGameService.start(spawnCFrame: CFrame)
	hubSpawn = spawnCFrame

	State.provide("minigames", function(player)
		local b = Profiles.get(player).balance
		return {
			queue = queueOf(player),
			waiting = waiting(),
			inMatch = inMatch[player] ~= nil,
			entry = Config.MiniGames.EntryTokens,
			dailyCap = Config.MiniGames.DailyTokenCap,
			linked = b.linked,
		}
	end)

	Remotes.handle("QueueJoin", 20, function(player, gameId: any, mode: any)
		local ok, message = MiniGameService.join(player, gameId, mode)
		State.push(player)
		return { ok = ok, message = message }
	end)
	-- question round answers (checked on the server when the question closes)
	Remotes.handle("QuizAnswer", 30, function(player, questionId: any, choice: any)
		return QuizRound.answer(player, questionId, choice)
	end)
	Remotes.handle("QueueLeave", 20, function(player)
		MiniGameService.leave(player)
		return { ok = true }
	end)

	-- server shutting down mid-match: give the entries back now rather than in 2 hours
	game:BindToClose(function()
		for id in openMatches do
			task.spawn(Api.minigameCancel, id)
		end
		task.wait(3)
	end)

	Players.PlayerRemoving:Connect(function(player)
		local key = queueOf(player)
		removeFromQueues(player)
		if key then
			sendQueueStatus(key)
		end
	end)
end

return MiniGameService
