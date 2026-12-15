--!strict
-- Leaderboards: all-time XP and this week's XP, both from the website, top 10 on two boards in the hub.
--   * Only linked students on a ranked track appear: the A Level fast track is hidden (Tracks.ranked), and a
--     student who moves onto it is taken off the boards.
--   * Scores go into OrderedDataStores ("BoardXp" and "BoardWeek-w<week>", a new one each Monday, so the weekly
--     board starts again by itself). Names on the boards are Roblox usernames, never website names.
--   * The weekly board needs the website's profile field `week_xp` (PROPOSED); until it sends one, the weekly
--     board stays empty outside test mode.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Boards = require(ReplicatedStorage.Shared.Boards)
local Format = require(ReplicatedStorage.Shared.Format)
local Tracks = require(ReplicatedStorage.Shared.Tracks)
local Api = require(script.Parent.Api)
local Profiles = require(script.Parent.Profiles)
local Store = require(script.Parent.Store)

type Board = { rows: { TextLabel }, footer: TextLabel }

local LeaderboardService = {}

-- test mode (fake website) writes to separate stores, so test scores never reach the real boards
local function allStore(): string
	return if Api.isMock() then "BoardXpTest" else "BoardXp"
end
local function weekStore(): string
	return (if Api.isMock() then "BoardWeekTest-" else "BoardWeek-") .. Boards.weekKey(os.time())
end

type Written = { at: number, xp: number?, week: number?, weekKey: string?, removed: boolean? }
local written: { [Player]: Written } = {}
local names: { [number]: string } = {}

local function nameOf(userId: number): string
	local cached = names[userId]
	if cached then
		return cached
	end
	local p = Players:GetPlayerByUserId(userId)
	local name = p and p.Name or nil
	if not name then
		local ok, n = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		name = if ok and type(n) == "string" then n else "Student"
	end
	names[userId] = name :: string
	return name :: string
end

-- write this player's scores (at most every WriteEverySeconds unless forced)
local function write(player: Player, force: boolean?)
	local b = Profiles.get(player).balance
	if not Profiles.get(player).loaded or not b.linked then
		return
	end
	local w: Written = written[player] or { at = 0, removed = false }
	written[player] = w
	local key = tostring(player.UserId)
	if not Tracks.ranked(b.linked, b.tier) then
		if not w.removed then
			w.removed = true
			Store.removeScore(allStore(), key)
			Store.removeScore(weekStore(), key)
		end
		return
	end
	w.removed = false
	local wk = Boards.weekKey(os.time())
	local changed = (b.xp ~= nil and b.xp ~= w.xp) or (b.weekXp ~= nil and (b.weekXp ~= w.week or wk ~= w.weekKey))
	if not changed or (not force and os.clock() - w.at < Boards.WriteEverySeconds) then
		return
	end
	w.at = os.clock()
	if b.xp then
		Store.setScore(allStore(), key, b.xp)
		w.xp = b.xp
	end
	if b.weekXp then
		Store.setScore(weekStore(), key, b.weekXp)
		w.week, w.weekKey = b.weekXp, wk
	end
end

-- test mode only: a few made-up rows so the boards can be seen with one player
local FAKE = { { "TestOwl", 5200, 410 }, { "TestFox", 4100, 260 }, { "TestBear", 3300, 520 }, { "TestCat", 2100, 90 }, { "TestYak", 900, 150 } }

local function fill(board: Board, list: { Store.Score }, which: string)
	local rows: { { name: string, value: number } } = {}
	for _, s in list do
		local id = tonumber(s.key)
		if id then
			table.insert(rows, { name = nameOf(id), value = s.value })
		end
	end
	if Api.isMock() then
		for _, f in FAKE do
			table.insert(rows, { name = f[1] :: string, value = (if which == "all" then f[2] else f[3]) :: number })
		end
		table.sort(rows, function(a: { name: string, value: number }, b: { name: string, value: number }): boolean
			return a.value > b.value
		end)
	end
	for i, label in board.rows do
		local r = rows[i]
		label.Text = if r then string.format("%d.  %s   %s XP", i, r.name, Format.number(r.value)) else ""
	end
	if which == "week" then
		local left = Boards.weekEndsIn(os.time())
		board.footer.Text = if #rows == 0 then "Study this week to get on the board" else string.format("Starts again in %dd %dh", left // 86400, (left % 86400) // 3600)
	else
		board.footer.Text = if #rows == 0 then "Link your account and study to get on the board" else "XP from studying and playing"
	end
end

function LeaderboardService.start(boards: { [string]: Board })
	Profiles.onChanged(function(player)
		write(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		write(player, true)
		written[player] = nil
	end)
	task.spawn(function()
		while true do
			local okAll, all = Store.top(allStore(), Boards.Size)
			if okAll and boards.all then
				fill(boards.all, all, "all")
			end
			local okWeek, week = Store.top(weekStore(), Boards.Size)
			if okWeek and boards.week then
				fill(boards.week, week, "week")
			end
			task.wait(Boards.RefreshSeconds)
			-- scores that changed since the last write (throttled) go in now
			for _, p in Players:GetPlayers() do
				task.spawn(write, p, false)
			end
		end
	end)
end

return LeaderboardService
