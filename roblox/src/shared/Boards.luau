--!strict
-- Leaderboards: all-time XP and this week's XP (from the website), top 10, on two boards in the hub.
-- Only linked students on a ranked track (Tracks.ranked: not the A Level fast track) appear.
-- The weekly board starts again every Monday 00:00 UTC.
local Boards = {}

Boards.Size = 10 -- rows on each board
Boards.RefreshSeconds = 60 -- how often the boards are re-read
Boards.WriteEverySeconds = 120 -- how often one player's score is written (DataStore limits)

local DAY = 86400

-- week number counted from Monday 29 Dec 1969 (1 Jan 1970 was a Thursday)
function Boards.weekKey(t: number): string
	return "w" .. tostring(math.floor((math.floor(t / DAY) + 3) / 7))
end

-- seconds until the weekly board starts again
function Boards.weekEndsIn(t: number): number
	local days = math.floor(t / DAY) + 3
	local nextMonday = (math.floor(days / 7) + 1) * 7 - 3
	return nextMonday * DAY - t
end

return Boards
