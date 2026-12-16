--!strict
-- Tutor events (no Roblox needed, so it's tested in tests/run.luau). The tutor switches them on in the website's
-- Tutor HQ; the game API answers with `events: { double_xp: bool, live_quiz_at: timestamp or null }`. Anything
-- missing or of the wrong type counts as off.
local Config = require(script.Parent.Config)
local IsoTime = require(script.Parent.IsoTime)

local EventRules = {}

export type Events = { doubleXp: boolean, liveQuizAt: number? }

EventRules.Off = { doubleXp = false, liveQuizAt = nil } :: Events

-- the website's `events` field (nil, or anything else that isn't a table = all off)
function EventRules.parse(raw: any): Events
	if type(raw) ~= "table" then
		return { doubleXp = false, liveQuizAt = nil }
	end
	local at: number? = nil
	if type(raw.live_quiz_at) == "string" then
		at = IsoTime.parse(raw.live_quiz_at)
	elseif type(raw.live_quiz_at) == "number" and raw.live_quiz_at > 0 then
		at = raw.live_quiz_at -- unix seconds, in case the website sends a number
	end
	return { doubleXp = raw.double_xp == true, liveQuizAt = at }
end

-- where the live quiz is at `now`: "none" (no quiz set), "soon" (still to come), "now" (start it; a server that
-- sees it later than LateSeconds after the start leaves it: "over")
function EventRules.phase(now: number, at: number?): "none" | "soon" | "now" | "over"
	if not at then
		return "none"
	end
	if now < at then
		return "soon"
	end
	if now - at <= Config.Events.LiveQuiz.LateSeconds then
		return "now"
	end
	return "over"
end

-- the warnings due between two moments (seconds before the start, from Config.Events.LiveQuiz.WarnAt): the ones
-- whose moment falls in (before, now]. A server that starts 2 minutes before the quiz only gives the later ones.
function EventRules.warnings(at: number, before: number, now: number): { number }
	local out = {}
	for _, s in Config.Events.LiveQuiz.WarnAt do
		local t = at - s
		if t > before and t <= now then
			table.insert(out, s)
		end
	end
	table.sort(out, function(a: number, b: number): boolean
		return a > b
	end)
	return out
end

-- the XP boost to show during exam week: the website doubles the XP it pays on top of the boost (which is capped
-- at Config.Boosts.MaxXp), so 2.75x becomes 5.5x. With DoubleXpOverCap = false it stays inside the cap.
function EventRules.xpShown(boost: number, doubleXp: boolean): number
	if not doubleXp then
		return boost
	end
	if Config.Events.DoubleXpOverCap then
		return boost * 2
	end
	return math.min(boost * 2, Config.Boosts.MaxXp)
end

-- the live quiz's scoreboard: most right first, then the least time (ms); ties share nothing, the order is stable
function EventRules.rank(rows: { { id: number, right: number, ms: number } }): { { id: number, right: number, ms: number } }
	type Row = { id: number, right: number, ms: number }
	local out: { Row } = table.clone(rows)
	table.sort(out, function(a: Row, b: Row): boolean
		if a.right ~= b.right then
			return a.right > b.right
		end
		if a.ms ~= b.ms then
			return a.ms < b.ms
		end
		return a.id < b.id
	end)
	return out
end

-- "4:05" / "0:09" for the countdown on the HUD
function EventRules.clock(seconds: number): string
	local s = math.max(0, math.floor(seconds))
	if s >= 3600 then
		return string.format("%d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60)
	end
	return string.format("%d:%02d", s // 60, s % 60)
end

return EventRules
