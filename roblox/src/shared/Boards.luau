--!strict
-- Leaderboards: all-time XP and this week's XP, top 10, on two boards in the hub. Both come from the website's
-- "leaderboard" action (the one board the game and the website share): same scores, A Level students left out.
-- The weekly board starts again every Monday 00:00 Mauritius time (Sunday 20:00 UTC).
local Boards = {}

Boards.Size = 10 -- rows on each board
Boards.RefreshSeconds = 60 -- how often the boards are re-read from the website
Boards.NameSeconds = 3600 -- how long a Roblox name is cached
Boards.Placeholder = "Student" -- a row whose student hasn't linked the game (roblox_id null)

local DAY = 86400
local OFFSET = 4 * 3600 -- Mauritius is UTC+4 (no daylight saving)

-- week number counted from a Monday, in Mauritius time (1 Jan 1970 was a Thursday)
function Boards.weekKey(t: number): string
	return "w" .. tostring(math.floor((math.floor((t + OFFSET) / DAY) + 3) / 7))
end

-- seconds until the weekly board starts again (the website's resets_at says the same; this is the fallback)
function Boards.weekEndsIn(t: number): number
	local local_ = t + OFFSET
	local days = math.floor(local_ / DAY) + 3
	local nextMonday = (math.floor(days / 7) + 1) * 7 - 3
	return nextMonday * DAY - local_
end

-- the text of one board row. Names are Roblox names only, never website names.
function Boards.rowText(rank: number, name: string, xp: number, formatNumber: (number) -> string): string
	return string.format("%d.  %s   %s XP", rank, name, formatNumber(xp))
end

return Boards
