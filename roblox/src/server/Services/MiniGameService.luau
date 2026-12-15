--!strict
-- Phase 7: mini-game queues and matches.
--
-- Token flow for one match (all on the server; clients only ask to join a queue):
--   1. Read each player's balance (website) and today's record (DailyLedger).
--   2. MiniGameRules.decidePaid: who plays for tokens and who plays for fun, and why.
--   3. Charge each paid player the 5-token entry (Api.spend, request id per match + player).
--      If too few could pay, the ones charged get their entry back and the game is for fun.
--   4. Run the game; it returns the ranking.
--   5. MiniGameRules.payouts: pot to the winners, cut to the daily caps. Never boosted.
--   6. Record the day (DailyLedger) and report every linked player's result to the website.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Rules = require(ReplicatedStorage.Shared.MiniGameRules)
local Api = require(script.Parent.Api)
local DailyLedger = require(script.Parent.DailyLedger)
local Profiles = require(script.Parent.Profiles)
local Remotes = require(script.Parent.Remotes)
local State = require(script.Parent.State)
local Common = require(script.Parent.Parent.MiniGames.Common)

local GAMES: { Common.Game } = {
	require(script.Parent.Parent.MiniGames.FallingTiles) :: any,
	require(script.Parent.Parent.MiniGames.OrbRush) :: any,
}

local MiniGameService = {}

local queues: { [string]: { Player } } = {}
local countdowns: { [string]: number } = {} -- mode -> seconds left
local inMatch: { [Player]: string } = {}
local arenaUsed: { [number]: boolean } = {}
local hubSpawn: CFrame = CFrame.new(0, 4, 0)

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

	-- 1. balances and today's records, fetched in parallel
	local daily: { [number]: Rules.Daily } = {}
	local pendingReads = #players
	for _, p in players do
		task.spawn(function()
			Profiles.refresh(p, 10)
			daily[p.UserId] = DailyLedger.get(p.UserId)
			pendingReads -= 1
		end)
	end
	while pendingReads > 0 do
		task.wait(0.1)
	end

	-- 2. who plays for tokens
	local entrants: { Rules.Entrant } = {}
	for _, p in players do
		local b = Profiles.get(p).balance
		table.insert(entrants, {
			userId = p.UserId,
			linked = b.linked,
			tokens = b.tokens,
			team = teams and teams[p.UserId] or nil,
			daily = daily[p.UserId],
		})
	end
	local paid, reasons = Rules.decidePaid(entrants, mode)

	-- 3. charge entries
	local charged: { [number]: boolean } = {}
	local byId: { [number]: Player } = {}
	for _, p in players do
		byId[p.UserId] = p
	end
	local pendingCharges = 0
	for id in paid do
		pendingCharges += 1
		task.spawn(function()
			local p = byId[id]
			local r, balance = Api.spend(id, "tokens", Config.MiniGames.EntryTokens, "minigame:" .. matchId, "mge-" .. matchId .. "-" .. id)
			if r.ok then
				charged[id] = true
				if balance then
					Profiles.setBalance(p, balance)
				end
			else
				(paid :: any)[id] = nil
				reasons[id] = r.error or "Couldn't take your entry, so this one is for fun"
			end
			pendingCharges -= 1
		end)
	end
	while pendingCharges > 0 do
		task.wait(0.1)
	end
	local refundAll = false
	if next(paid) and not Rules.hasPaidOpponents(entrants, paid, cfg.Teams) then
		refundAll = true
		for id in paid do
			reasons[id] = "Not enough players could pay, so this one is for fun (entry given back)"
		end
		paid = {}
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
			pot = (function()
				local n = 0
				for _ in paid do
					n += 1
				end
				return n * Config.MiniGames.EntryTokens
			end)(),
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
		-- give everyone their entry back: one group = a draw
		local all = {}
		for _, p in players do
			table.insert(all, p.UserId)
		end
		ranking = { all }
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
	if #missing > 0 then
		table.insert(ranking, missing)
	end

	-- 5. payouts (never boosted)
	local prize, refund = Rules.payouts(mode, ranking, paid, daily)
	if refundAll then
		for id in charged do
			refund[id] = Config.MiniGames.EntryTokens
		end
	end

	-- 6. record and report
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
		local opponents = {}
		for _, o in players do
			if o ~= p and not (teams and teams[o.UserId] == teams[id]) then
				table.insert(opponents, o.UserId)
			end
		end
		local won = prize[id] or 0
		local back = refund[id] or 0
		task.spawn(function()
			DailyLedger.record(id, mode, won, opponents)
			if Profiles.get(p).balance.linked or charged[id] then
				local r, balance = Api.reportMiniGame(id, {
					matchId = matchId,
					mode = mode,
					game = chosen.name,
					place = placeOf[id] or #players,
					players = #players,
					paid = charged[id] == true,
					tokens = won,
					refund = back,
					opponents = opponents,
				})
				if r.ok and balance and Common.present(p) then
					Profiles.setBalance(p, balance)
				elseif not r.ok then
					warn("[MiniGames] report failed for " .. id .. ": " .. tostring(r.error))
				end
			end
		end)
		if Common.present(p) then
			Remotes.fire(p, "Match", "end", {
				game = chosen.label,
				place = placeOf[id],
				players = #players,
				paid = charged[id] == true and not refundAll,
				tokens = won,
				refund = back,
				ranking = names,
				reason = reasons[id],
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
		if cfg.Teams and count % 2 == 1 then
			count -= 1 -- even teams
		end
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
	Remotes.handle("QueueLeave", 20, function(player)
		MiniGameService.leave(player)
		return { ok = true }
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
