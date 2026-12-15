--!strict
-- Level tracks: what a student's website level (tier) means in the game.
--   O  (O Level)            normal tycoon track, on the leaderboards
--   AS (AS Level, one year) normal tycoon track, on the leaderboards, and a milestone at 365 days enrolled
--                           (the website's profile.track.as_year_at is the date)
--   A  (A Level, A2)        the fast track: cheaper stages and shorter week-gates (profile.track.cost_percent and
--                           gate_divisor), and left off the leaderboards by the website (track.on_leaderboards)
-- A milestone is a one-off: a permanent title in the game and a one-off reward the WEBSITE decides and pays
-- (API v6 "milestone"). The tycoon's own completion is a milestone for every track.
local Config = require(script.Parent.Config)

export type Milestone = {
	id: string, -- sent to the website as `milestone`
	title: string, -- the title id it unlocks (Titles.luau)
	label: string, -- what the player is told
	days: number?, -- reached after this many days enrolled (or at the website's date for it, see Tracks.reached)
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

Tracks.AsYearDays = 365 -- the website's economy rule as_milestone_days

Tracks.List = {
	O = { id = "O", label = "O Level", fastTrack = false, ranked = true, milestones = {} },
	AS = {
		id = "AS",
		label = "AS Level",
		fastTrack = false,
		ranked = true,
		milestones = {
			{ id = "as_one_year", title = "as_year", label = "One full year of AS study. Well done!", days = Tracks.AsYearDays },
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

-- on the leaderboards? The website decides (profile.track.on_leaderboards: false for A Level and tutors); without
-- it, the tier does. Only shown in the Awards menu: the boards themselves come from the website.
function Tracks.ranked(linked: boolean, tier: string?, onLeaderboards: boolean?): boolean
	if not linked then
		return false
	elseif onLeaderboards ~= nil then
		return onLeaderboards
	end
	return not Tracks.isFastTrack(tier) and Tracks.of(tier).ranked
end

-- the milestone with this id (what the website calls it), or nil
function Tracks.byId(id: string): Milestone?
	if id == Tracks.Complete.id then
		return Tracks.Complete
	end
	for _, t in Tracks.List do
		for _, m in t.milestones do
			if m.id == id then
				return m
			end
		end
	end
	return nil
end

-- milestones reached by time enrolled (the tycoon completion one is checked by the tycoon). dueAt is the website's
-- date for it (profile.track.as_year_at, unix time): when known it decides, otherwise days enrolled do.
function Tracks.reached(tier: string?, daysEnrolled: number, dueAt: number?, now: number?): { Milestone }
	local out = {}
	for _, m in Tracks.of(tier).milestones do
		local due = if dueAt and now then now >= dueAt else (m.days ~= nil and daysEnrolled >= m.days)
		if m.days and due then
			table.insert(out, m)
		end
	end
	return out
end

return Tracks
