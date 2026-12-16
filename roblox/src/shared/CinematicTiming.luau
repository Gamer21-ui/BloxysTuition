--!strict
-- The first-join cinematic's timeline (pure, tested; client/Intro.luau plays it). Fixed marks in seconds into the
-- intro track, all in Config.Cinematic:
--   0 .. FadeIn             bars in, fade up from black
--   Camera keys             wide aerial drift, descend over the buildings, toward the plaza, swoop onto it
--   TitleAt / SubtitleAt    "Welcome to Bloxy's Academy" pops, then "The comeback starts now"
--   TitlesOutAt (+Seconds)  the titles fade
--   StoryAt (+TypeSeconds)  "Your story starts here..." is typed out
--   BlackAt .. BarsOutAt    the words fade, the scene goes to black
--   BarsOutAt .. End        the bars open onto the tutorial
-- The clock follows the track's own position while it plays (a stall while it buffers can't put the shots out of
-- step with the music), keeps counting when the looped track starts over, and runs on the wall clock without it.
local Config = require(script.Parent.Config)

local CinematicTiming = {}

-- 0 before a, 1 after b, a straight line between
function CinematicTiming.ramp(t: number, a: number, b: number): number
	if b <= a then
		return if t >= a then 1 else 0
	end
	return math.clamp((t - a) / (b - a), 0, 1)
end

local function ease(kind: string?, u: number): number
	if kind == "linear" then
		return u
	elseif kind == "in" then
		return u * u * u -- speeding up
	elseif kind == "out" then
		return 1 - (1 - u) ^ 4 -- landing
	end
	return (1 - math.cos(math.pi * u)) / 2 -- sine: smooth in and out
end

-- the camera at time t: its position (x, y, z) and the height it looks at, at the plaza centre (0, lookY, 0)
function CinematicTiming.camera(t: number): (number, number, number, number)
	local keys = Config.Cinematic.Camera
	local k1, k2 = keys[1], keys[1]
	if t <= keys[1].t then
		k2 = keys[1]
	elseif t >= keys[#keys].t then
		k1, k2 = keys[#keys], keys[#keys]
	else
		for i = 2, #keys do
			if t <= keys[i].t then
				k1, k2 = keys[i - 1], keys[i]
				break
			end
		end
	end
	local u = if k2.t > k1.t then ease(k2.ease, (t - k1.t) / (k2.t - k1.t)) else 1
	local a = math.rad(k1.a + (k2.a - k1.a) * u)
	local r = k1.r + (k2.r - k1.r) * u
	local h = k1.h + (k2.h - k1.h) * u
	local y = k1.y + (k2.y - k1.y) * u
	return math.sin(a) * r, h, math.cos(a) * r, y
end

-- the marks in order; nil when they are, else what is out of order (tests and a warning in Studio)
function CinematicTiming.problem(): string?
	local C = Config.Cinematic
	local names = { "FadeIn", "TitleAt", "SubtitleAt", "TitlesOutAt", "the titles' fade end", "StoryAt", "the typing's end", "BlackAt", "BarsOutAt", "End" }
	local at: { number } = {
		C.FadeIn,
		C.TitleAt,
		C.SubtitleAt,
		C.TitlesOutAt,
		C.TitlesOutAt + C.TitlesOutSeconds,
		C.StoryAt,
		C.StoryAt + C.TypeSeconds,
		C.BlackAt,
		C.BarsOutAt,
		C.End,
	}
	for i = 2, #at do
		if at[i] < at[i - 1] then
			return names[i] .. " comes before " .. names[i - 1]
		end
	end
	local keys = C.Camera
	if #keys < 2 or keys[1].t ~= 0 then
		return "the camera keys must start at 0"
	end
	for i = 2, #keys do
		if keys[i].t <= keys[i - 1].t then
			return "camera key " .. i .. " is not after key " .. (i - 1)
		end
	end
	if keys[#keys].t < C.BarsOutAt then
		return "the camera keys end before BarsOutAt"
	end
	return nil
end

export type Clock = { now: number, base: number, length: number, fromTrack: boolean }

-- trackLength: the intro Sound's TimeLength, or nil when it didn't load (the clock then runs FallbackSpeed fast)
function CinematicTiming.clock(trackLength: number?): Clock
	local ok = type(trackLength) == "number" and trackLength > 1
	return { now = 0, base = 0, length = if ok then trackLength :: number else 0, fromTrack = ok }
end

-- advance the clock: dt = wall seconds since the last tick, pos = the track's TimePosition while it plays (nil
-- while it doesn't). Never runs backwards.
function CinematicTiming.tick(c: Clock, dt: number, pos: number?): number
	if c.fromTrack and pos and pos > 0 then
		local p = pos + c.base
		if p < c.now - c.length / 2 then
			c.base += c.length -- the looped track started over
			p = pos + c.base
		end
		c.now = math.max(c.now, p)
	else
		-- no track, or it is buffering / stopped: keep going on the wall clock
		c.now += dt * (if c.fromTrack then 1 else Config.Cinematic.FallbackSpeed)
	end
	return c.now
end

-- seconds a tutorial card stays before its Next unlocks (School, Build, Game, Pad, Ready)
function CinematicTiming.unlock(card: string): number
	local v = (Config.Cinematic.Unlock :: { [string]: number })[card]
	return if type(v) == "number" and v >= 0 then v else 5
end

return CinematicTiming
