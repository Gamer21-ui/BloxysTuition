--!strict
-- Phase 7: mini-game queues and matches.
--
-- Token flow for one match (API v2; all on the server, clients only ask to join a queue):
--   1. Api.minigameStart: the website takes the 5-token entries from everyone who can still win something
--      and says, for the others, why they play for nothing.
--   2. Run the game; it returns the ranking.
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

local GAMES: { Common.Game } = {
	require(script.Parent.Parent.MiniGames.FallingTiles) :: any,
	require(script.Parent.Parent.MiniGames.OrbRush) :: any,
	require(script.Parent.Parent.MiniGames.QuizBattle) :: any,
}
local QuizRound = require(script.Parent.Parent.MiniGames.QuizRound)

local MiniGameService = {}

local queues: { [string]: { Player } } = {}
local countdowns: { [string]: number } = {} -- mode -> seconds left
local inMatch: { [Player]: string } = {}
local arenaUsed: { [number]: boolean } = {}
local hubSpawn: CFrame = CFrame.new(0, 4, 0)
local openMatches: { [string]: boolean } = {} -- started on the website, not yet finished or cancelled

for _, mode in Config.MiniGames.ModeOrder do
	queues[mode] = {}
end

local function queueOf(player: Player): string?
	for mode, list in queues do
		if table.find(list, player) then
			return mode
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

local function sendQueueStatus(mode: string)
	local cfg = Config.MiniGames.Modes[mode]
	for _, p in queues[mode] do
		Remotes.fire(p, "Match", "queue", {
			mode = mode,
			label = cfg.Label,
			count = #queues[mode],
			needed = cfg.MinPlayers,
			max = cfg.MaxPlayers,
			countdown = countdowns[mode],
		})
		State.push(p)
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

-- ---------------------------------------------------------------- one match

local function runMatch(mode: string, players: { Player })
	local cfg = Config.MiniGames.Modes[mode]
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
	local rStart, started = Api.minigameStart(matchId, mode, list)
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

	-- pick a game that supports this mode
	local options: { Common.Game } = {}
	for _, g in GAMES do
		if g.modes[mode] then
			table.insert(options, g)
		end
	end
	local chosen: Common.Game = options[math.random(1, #options)]

	for _, p in players do
		Remotes.fire(p, "Match", "start", {
			matchId = matchId,
			mode = mode,
			modeLabel = cfg.Label,
			game = chosen.label,
			blurb = chosen.blurb,
			paid = paid[p.UserId] == true,
			reason = reasons[p.UserId],
			entry = Config.MiniGames.EntryTokens,
			pot = pot,
			team = teams and teams[p.UserId] or nil,
		})
	end
	task.wait(2.5)

	-- 4. play
	local ctx: Common.Context = {
		matchId = matchId,
		mode = mode,
		origin = arenaOrigin(slot :: number),
		players = players,
		teams = teams,
		handicap = Rules.handicap(teams),
		status = function(text)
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
				game = chosen.label,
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

local function startCountdown(mode: string)
	if countdowns[mode] then
		return
	end
	local cfg = Config.MiniGames.Modes[mode]
	countdowns[mode] = Config.MiniGames.QueueCountdown
	task.spawn(function()
		while countdowns[mode] and countdowns[mode] > 0 do
			if #queues[mode] < cfg.MinPlayers then
				countdowns[mode] = nil
				sendQueueStatus(mode)
				return
			end
			if #queues[mode] >= cfg.MaxPlayers then
				break
			end
			sendQueueStatus(mode)
			task.wait(1)
			if countdowns[mode] then
				countdowns[mode] -= 1
			end
		end
		countdowns[mode] = nil
		if #queues[mode] < cfg.MinPlayers then
			sendQueueStatus(mode)
			return
		end
		local count = math.min(#queues[mode], cfg.MaxPlayers)
		local players: { Player } = {}
		for _ = 1, count do
			table.insert(players, table.remove(queues[mode], 1) :: Player)
		end
		task.spawn(runMatch, mode, players)
		sendQueueStatus(mode)
		if #queues[mode] >= cfg.MinPlayers then
			startCountdown(mode)
		end
	end)
end

function MiniGameService.join(player: Player, mode: any): (boolean, string)
	if type(mode) ~= "string" or not Config.MiniGames.Modes[mode] then
		return false, "Unknown mode."
	end
	if inMatch[player] then
		return false, "You're already in a match."
	end
	if queueOf(player) == mode then
		return true, "You're already in this queue."
	end
	removeFromQueues(player)
	table.insert(queues[mode], player)
	sendQueueStatus(mode)
	local cfg = Config.MiniGames.Modes[mode]
	if #queues[mode] >= cfg.MinPlayers then
		startCountdown(mode)
	end
	return true, "Joined the " .. cfg.Label .. " queue."
end

function MiniGameService.leave(player: Player)
	local mode = queueOf(player)
	removeFromQueues(player)
	Remotes.fire(player, "Match", "left", {})
	if mode then
		sendQueueStatus(mode)
	end
	State.push(player)
end

function MiniGameService.start(spawnCFrame: CFrame)
	hubSpawn = spawnCFrame

	State.provide("minigames", function(player)
		local b = Profiles.get(player).balance
		return {
			queue = queueOf(player),
			inMatch = inMatch[player] ~= nil,
			entry = Config.MiniGames.EntryTokens,
			dailyCap = Config.MiniGames.DailyTokenCap,
			linked = b.linked,
		}
	end)

	Remotes.handle("QueueJoin", 20, function(player, mode: any)
		local ok, message = MiniGameService.join(player, mode)
		State.push(player)
		return { ok = ok, message = message }
	end)
	-- Quiz Battle answers (checked on the server when the question closes)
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
		local mode = queueOf(player)
		removeFromQueues(player)
		if mode then
			sendQueueStatus(mode)
		end
	end)
end

return MiniGameService
