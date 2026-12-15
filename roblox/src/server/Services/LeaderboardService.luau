--!strict
-- Leaderboards: all-time XP and this week's XP, top 10 on two boards in the hub, read from the website's
-- "leaderboard" action (API v5/v6). The website keeps the scores, so the game and the website always agree:
--   * all-time = every XP ever earned (profile.alltime_xp), weekly = XP since Monday 00:00 Mauritius time
--     (profile.week_xp, before multipliers), starting again at resets_at (Sunday 20:00 UTC).
--   * A Level (fast track) students and tutors are left off by the website itself.
--   * Rows carry no names: each shows the Roblox name of its roblox_id (Players:GetNameFromUserIdAsync, cached),
--     or "Student" for a student who hasn't linked the game. Website names are never shown on a board.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Boards = require(ReplicatedStorage.Shared.Boards)
local Format = require(ReplicatedStorage.Shared.Format)
local Api = require(script.Parent.Api)

type Board = { rows: { TextLabel }, footer: TextLabel }

local LeaderboardService = {}

local names: { [number]: { name: string, at: number } } = {}

local function nameOf(userId: number?): string
	if not userId then
		return Boards.Placeholder
	end
	local p = Players:GetPlayerByUserId(userId)
	if p then
		return p.Name
	end
	local cached = names[userId]
	if cached and os.clock() - cached.at < Boards.NameSeconds then
		return cached.name
	end
	local ok, n = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	local name = if ok and type(n) == "string" then n else Boards.Placeholder
	names[userId] = { name = name, at = os.clock() }
	return name
end

local function fill(board: Board, page: Api.BoardPage)
	for i, label in board.rows do
		local r = page.rows[i]
		label.Text = if r then Boards.rowText(r.rank, r.testName or nameOf(r.userId), r.xp, Format.number) else ""
	end
	if page.board == "weekly" then
		local now = os.time()
		local left = if page.resetsAt and page.resetsAt > now then page.resetsAt - now else Boards.weekEndsIn(now)
		board.footer.Text = if #page.rows == 0 then "Study this week to get on the board" else string.format("Starts again in %dd %dh", left // 86400, (left % 86400) // 3600)
	else
		board.footer.Text = if #page.rows == 0 then "Link your account and study to get on the board" else "XP from studying and playing"
	end
end

local function refresh(boards: { [string]: Board })
	if not Api.isConfigured() or not Api.canUse("leaderboard") then
		for _, b in boards do
			b.footer.Text = "The boards wake up once the game is linked to the study site"
		end
		return
	end
	for key, which in { all = "alltime", week = "weekly" } :: { [string]: "alltime" | "weekly" } do
		local board = boards[key]
		if board then
			local r, page = Api.leaderboard(which, Boards.Size)
			if r.ok and page then
				fill(board, page)
			end -- on an error the board keeps what it showed last time
		end
	end
end

function LeaderboardService.start(boards: { [string]: Board })
	task.spawn(function()
		while true do
			local ok, err = pcall(refresh, boards)
			if not ok then
				warn("[Leaderboard] " .. tostring(err))
			end
			task.wait(Boards.RefreshSeconds)
		end
	end)
end

return LeaderboardService
