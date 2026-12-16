--!strict
-- The first-join cinematic's timeline (pure, tested; client/Intro.luau plays it). Fixed marks in seconds into the
-- intro track, all in Config.Cinematic:
--   0 .. FadeIn             bars in, fade up from black
--   Camera keys             wide aerial drift (3..12), toward the plaza (31..34), swoop onto it (34..42), orbit
--                           under the titles (42..68), crane up and away under the story line (84..106)
--   Tours                   12..31 fly past the player's plot, the arenas and the 1v1 pad; 68..81 the book, the
--                           kiosks and the match pads (dips to black between)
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

local function keyPose(t: number): (number, number, number, number, number, number)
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
	return math.sin(a) * r, h, math.cos(a) * r, 0, y, 0
end

-- The fly-pasts (Config.Cinematic.Tours). A spot is where the server says something is: from / to (the same
-- point, or the two ends of a row the camera tracks along) and its size.
export type Vec = { x: number, y: number, z: number }
export type Spot = { from: Vec, to: Vec, size: number }
export type Stretch = { spot: Spot, from: number, to: number, face: string, sweep: number, dist: number, height: number, glide: number }
export type Group = { stretches: { Stretch }, outTo: number }

-- per group, the stretches for the spots the server sent, in order, each running until the next one starts
-- (groups with none are left out)
function CinematicTiming.tour(spots: { [string]: Spot? }): { Group }
	local groups: { Group } = {}
	for _, g in Config.Cinematic.Tours do
		local out: { Stretch } = {}
		for _, e in g.stretches do
			local s = spots[e.spot]
			if s then
				table.insert(out, { spot = s, from = e.from, to = e.to, face = e.face, sweep = e.sweep, dist = e.dist, height = e.height, glide = e.glide })
			end
		end
		if #out > 0 then
			local first, last = g.stretches[1], g.stretches[#g.stretches]
			out[1].from, out[1].glide = first.from, first.glide
			out[#out].to = last.to
			for i = 1, #out - 1 do
				out[i].to = out[i + 1].from
			end
			table.insert(groups, { stretches = out, outTo = g.outTo })
		end
	end
	return groups
end

local function flyPose(e: Stretch, t: number): (number, number, number, number, number, number)
	local s = e.spot
	local u = CinematicTiming.ramp(t, e.from, e.to)
	local fx = s.from.x + (s.to.x - s.from.x) * u
	local fy = s.from.y + (s.to.y - s.from.y) * u
	local fz = s.from.z + (s.to.z - s.from.z) * u
	-- which way the camera looks (flat): along +Z, or out from / in to the plaza centre through the spot
	local dx, dz = 0, 1
	if e.face ~= "+z" then
		local len = math.sqrt(fx * fx + fz * fz)
		if len > 0.5 then
			dx, dz = fx / len, fz / len
			if e.face == "in" then
				dx, dz = -dx, -dz
			end
		end
	end
	local ang = math.rad(e.sweep * (u - 0.5))
	local c, sn = math.cos(ang), math.sin(ang)
	dx, dz = dx * c - dz * sn, dx * sn + dz * c
	local dist = s.size * e.dist
	return fx - dx * dist, fy + s.size * e.height, fz - dz * dist, fx, fy + s.size * 0.05, fz
end

local function blend(w: number, a1: number, a2: number, a3: number, a4: number, a5: number, a6: number, b1: number, b2: number, b3: number, b4: number, b5: number, b6: number): (number, number, number, number, number, number)
	local v = 1 - w
	return a1 * v + b1 * w, a2 * v + b2 * w, a3 * v + b3 * w, a4 * v + b4 * w, a5 * v + b5 * w, a6 * v + b6 * w
end

-- the camera at time t: its position (x, y, z) and the point it looks at. tours = CinematicTiming.tour(...), or
-- nil / empty for the Camera keys alone.
function CinematicTiming.camera(t: number, tours: { Group }?): (number, number, number, number, number, number)
	for _, g in tours or {} do
		local tour = g.stretches
		local first, last = tour[1], tour[#tour]
		if t >= first.from and t < last.to then
			for _, e in tour do
				if t < e.to then
					if e == first and e.glide > 0 and t < e.from + e.glide then
						-- glide in from the Camera path onto the first spot
						local w = ease("sine", CinematicTiming.ramp(t, e.from, e.from + e.glide))
						local p1, p2, p3, p4, p5, p6 = keyPose(e.from)
						local q1, q2, q3, q4, q5, q6 = flyPose(e, t)
						return blend(w, p1, p2, p3, p4, p5, p6, q1, q2, q3, q4, q5, q6)
					end
					return flyPose(e, t)
				end
			end
		elseif t >= last.to and t < g.outTo then
			-- on from the last spot back onto the Camera path, speeding up
			local w = ease("in", CinematicTiming.ramp(t, last.to, g.outTo))
			local p1, p2, p3, p4, p5, p6 = flyPose(last, last.to)
			local q1, q2, q3, q4, q5, q6 = keyPose(g.outTo)
			return blend(w, p1, p2, p3, p4, p5, p6, q1, q2, q3, q4, q5, q6)
		end
	end
	return keyPose(t)
end

-- how dark the dips between fly-past stretches are at t (0 = none, 1 = black at the cut)
function CinematicTiming.dip(t: number, tours: { Group }?): number
	local d = 0
	local w = Config.Cinematic.DipSeconds
	if w > 0 then
		for _, g in tours or {} do
			for i = 2, #g.stretches do
				d = math.max(d, 1 - math.abs(t - g.stretches[i].from) / w)
			end
		end
	end
	return math.max(d, 0)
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
	-- the fly-pasts: in order, each inside the cinematic, none while the titles are up
	local titlesFrom, titlesTo = C.TitleAt, C.TitlesOutAt + C.TitlesOutSeconds
	local prevEnd = C.FadeIn
	for gi, g in C.Tours do
		local list = g.stretches
		if #list == 0 then
			continue
		end
		for i, e in list do
			if e.to <= e.from or (i > 1 and e.from < list[i - 1].to) then
				return "fly-past " .. gi .. ", stretch " .. i .. " (" .. e.spot .. ") overlaps or runs backwards"
			end
		end
		local from, to = list[1].from, g.outTo
		if from < prevEnd or to < list[#list].to or to > C.BlackAt or (from < titlesTo and to > titlesFrom) then
			return "fly-past " .. gi .. " must come after the one before, end by its outTo and BlackAt, and miss the titles (" .. titlesFrom .. "-" .. titlesTo .. " s)"
		end
		prevEnd = to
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
