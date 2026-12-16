--!strict
-- The first-join cinematic's timeline, fitted to the intro music (pure, tested; client/Intro.luau plays it).
--   0 .. reveal       black bars in, the camera drops slowly from the sky (it is still coming down while it waits)
--   reveal            the big moment: the camera swoops in and "Welcome to Bloxy's Academy" appears. It lands on the
--                     loudest moment of the track: Config.Cinematic.RevealAt if set, else the first loud peak heard
--                     inside the reveal window (PlaybackLoudness), else the end of the window
--   reveal + Sub      "The comeback starts now"
--   storyAt           the titles go, "Your story starts here..." is typed out
--   fadeAt .. length  the bars open, the music fades: the cinematic and the music end together, into the game
-- With no track (not loaded, no id, failed) the same steps run on Config.Cinematic.FallbackSeconds.
local Config = require(script.Parent.Config)

local CinematicTiming = {}

export type Plan = {
	length: number, -- seconds the cinematic lasts (the track's, clamped)
	fromTrack: boolean, -- false = fallback timing
	winStart: number, -- the reveal can't come before this
	winEnd: number, -- nor after this (it happens here if no peak was heard)
	revealAt: number?, -- a fixed reveal time (Config.Cinematic.RevealAt, if it fits)
	subAfter: number, -- the subtitle, this long after the reveal
	storyAt: number, -- "Your story starts here..." starts
	fadeAt: number, -- the fade out starts (ends at length)
}

-- trackLength: Sound.TimeLength, or nil / 0 when the sound didn't load
function CinematicTiming.plan(trackLength: number?): Plan
	local C = Config.Cinematic
	local fromTrack = type(trackLength) == "number" and trackLength >= C.MinSeconds
	local length = if fromTrack then math.min(trackLength :: number, C.MaxSeconds) else C.FallbackSeconds
	local fadeAt = length - C.FadeSeconds
	local storyAt = fadeAt - C.StorySeconds
	-- the reveal comes after the drop has shown the academy, and leaves time for both titles before the story
	local winStart = math.max(C.MinDrop, length * C.WindowFrom)
	local winEnd = math.max(winStart, math.min(length * C.WindowTo, storyAt - C.TitleHold))
	local fixed: number? = nil
	if fromTrack and type(C.RevealAt) == "number" and C.RevealAt >= 1 and C.RevealAt <= storyAt - C.TitleHold then
		fixed = C.RevealAt
	end
	return {
		length = length,
		fromTrack = fromTrack,
		winStart = winStart,
		winEnd = winEnd,
		revealAt = fixed,
		subAfter = C.SubtitleAfter,
		storyAt = storyAt,
		fadeAt = fadeAt,
	}
end

-- Running peak detection while the track plays. Feed it PlaybackLoudness every frame with the track time;
-- it answers true once, at the reveal: a loud hit inside the window (at least PeakShare of the loudest heard so
-- far, and over PeakFloor), the fixed RevealAt, or the end of the window.
export type Detector = { plan: Plan, loudest: number, fired: boolean }

function CinematicTiming.detector(p: Plan): Detector
	return { plan = p, loudest = 0, fired = false }
end

function CinematicTiming.feed(d: Detector, t: number, loudness: number): boolean
	if d.fired then
		return false
	end
	local p = d.plan
	local C = Config.Cinematic
	local before = d.loudest
	if loudness > d.loudest then
		d.loudest = loudness
	end
	local hit = false
	if p.revealAt then
		hit = t >= p.revealAt
	elseif t >= p.winEnd then
		hit = true
	elseif t >= p.winStart and p.fromTrack then
		-- a new high (or close to it) after the build-up, and loud enough to be the big moment
		hit = loudness >= C.PeakFloor and loudness >= math.max(before, 1) * C.PeakShare
	end
	if hit then
		d.fired = true
	end
	return hit
end

return CinematicTiming
