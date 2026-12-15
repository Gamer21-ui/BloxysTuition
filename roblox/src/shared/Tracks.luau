--!strict
-- Level tracks: what a student's website level (tier) means in the game.
--   O  (O Level)            normal tycoon track, on the leaderboards
--   AS (AS Level, one year) normal tycoon track, on the leaderboards, and a milestone after one year enrolled
--   A  (A Level, A2)        the fast track: cheaper stages and shorter week-gates (Config.Tycoon.FastTrack),
--                           and hidden from the leaderboards (the fast track would make the boards unfair)
-- A milestone is a one-off: a permanent title in the game and a one-off reward the WEBSITE decides and pays
-- (API "milestone", proposed). The tycoon's own completion is a milestone for every track.
local Config = require(script.Parent.Config)

export type Milestone = {
	id: string, -- sent to the website as `milestone`
	title: string, -- the title id it unlocks (Titles.luau)
	label: string, -- what the player is told
	weeks: number?, -- reached after this many weeks enrolled
}

export type Track = {
	id: string,
	label: string,
	fastTrack: boolean,
	ranked: boolean, -- shown on the leaderboards
	milestones: { Milestone },
}

local Tracks = {}

Tracks.Complete = {
	id = "tycoon_complete",
	title = "headmaster",
	label = "You finished your whole school!",
} :: Milestone

Tracks.List = {
	O = { id = "O", label = "O Level", fastTrack = false, ranked = true, milestones = {} },
	AS = {
		id = "AS",
		label = "AS Level",
		fastTrack = false,
		ranked = true,
		milestones = {
			{ id = "as_one_year", title = "as_year", label = "One full year of AS study. Well done!", weeks = 52 },
		},
	},
	A = { id = "A", label = "A Level fast track", fastTrack = true, ranked = false, milestones = {} },
} :: { [string]: Track }

-- unknown or missing tier: the normal track (not linked yet, or a level the game doesn't know)
function Tracks.of(tier: string?): Track
	local t = tier and Tracks.List[tier]
	if t then
		return t
	end
	return { id = tier or "?", label = "Student", fastTrack = false, ranked = true, milestones = {} }
end

-- the fast track follows Config.Tycoon.FastTrackTiers, so the tycoon prices and the boards always agree
function Tracks.isFastTrack(tier: string?): boolean
	return tier ~= nil and Config.Tycoon.FastTrackTiers[tier] == true
end

function Tracks.ranked(linked: boolean, tier: string?): boolean
	return linked and not Tracks.isFastTrack(tier) and Tracks.of(tier).ranked
end

-- milestones reached by time enrolled (the tycoon completion one is checked by the tycoon)
function Tracks.reached(tier: string?, daysEnrolled: number): { Milestone }
	local out = {}
	for _, m in Tracks.of(tier).milestones do
		if m.weeks and daysEnrolled >= m.weeks * 7 then
			table.insert(out, m)
		end
	end
	return out
end

return Tracks
