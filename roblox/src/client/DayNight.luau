--!strict
-- Day and night on each player's screen (nothing is sent over the network): the clock follows the shared server
-- time (Shared/DayCycle, Config.DayNight.CycleMinutes). Lamps (tag "Lamp") are off by day and glow at night; every
-- other light made by Kit.glow (tag "NightLight") dims to 30% by day. The book's light keeps glowing by day, dimmer.
-- At night: stars and a slow aurora (Config.DayNight.Stars / Aurora).
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local DayCycle = require(ReplicatedStorage.Shared.DayCycle)

local DayNight = {}

local OTHER_LIGHTS_BY_DAY = 0.3
local DAY = { brightness = 3, ambient = Color3.fromRGB(112, 122, 150), outdoor = Color3.fromRGB(150, 160, 185) }
local NIGHT = { brightness = 1.6, ambient = Color3.fromRGB(40, 50, 88), outdoor = Color3.fromRGB(58, 70, 120) }

local night = -1 -- last applied darkness (0 day .. 1 night)

-- ---------------------------------------------------------------- the night sky
-- Stars: the Sky's own (Roblox draws them; StarCount follows the night). The haze the hub's Atmosphere has by day
-- thins at night so they show. The aurora: three slow glowing ribbons (two Beams each, a wide faint one and a
-- narrow bright one) high in the north, kept round the camera like the sky itself. Only on at night, moved 10 times
-- a second: a handful of Beams, nothing more.
local DAY_HAZE, NIGHT_HAZE = 1.6, 0.35
local DAY_DENSITY, NIGHT_DENSITY = 0.32, 0.24

local sky: Sky? = nil
local aurora: { part: BasePart, beams: { { beam: Beam, base: number, phase: number, wide: boolean } } }? = nil

local function getSky(): Sky
	if sky and sky.Parent then
		return sky :: Sky
	end
	local found = Lighting:FindFirstChildOfClass("Sky")
	if not found then
		found = Instance.new("Sky") -- Roblox's default sky, with its sun, moon and stars
		found.Name = "NightSky"
		found.Parent = Lighting
	end
	sky = found
	return found :: Sky
end

local function makeAurora()
	local folder = Instance.new("Part")
	folder.Name = "Aurora"
	folder.Anchored = true
	folder.CanCollide = false
	folder.CanQuery = false
	folder.CanTouch = false
	folder.Transparency = 1
	folder.Size = Vector3.new(1, 1, 1)
	folder.CastShadow = false
	local beams = {}
	local colors = Config.DayNight.AuroraColors
	local H = Config.DayNight.AuroraHeight
	-- three ribbons, one behind the other, each a little higher and further off
	for i = 1, 3 do
		local y, z, half = H * (0.5 + 0.1 * i), -(650 + 120 * i), 600 + 80 * i
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(-half, y, z + (i - 2) * 90)
		a0.Parent = folder
		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(half, y + 40 * (i - 2), z - (i - 2) * 90)
		a1.Parent = folder
		local c0 = colors[(i - 1) % #colors + 1]
		local c1 = colors[i % #colors + 1]
		for _, wide in { true, false } do
			local b = Instance.new("Beam")
			b.Attachment0 = a0
			b.Attachment1 = a1
			b.FaceCamera = true
			b.Segments = 24
			b.LightEmission = 1
			b.LightInfluence = 0
			b.Width0 = if wide then 300 else 110
			b.Width1 = if wide then 260 else 90
			b.Color = ColorSequence.new(c0, c1)
			b.Enabled = false
			b.Parent = folder
			table.insert(beams, { beam = b, base = if wide then 0.86 else 0.72, phase = i * 1.7 + (if wide then 0.6 else 0), wide = wide })
		end
	end
	folder.Parent = workspace
	aurora = { part = folder, beams = beams }
end

-- the ribbons' glow for this much night (0 = gone), their slow wave, and where they hang (round the camera)
local function stepAurora(n: number, t: number)
	if not Config.DayNight.Aurora then
		return
	end
	if not aurora then
		if n < 0.3 then
			return
		end
		makeAurora()
	end
	local a = aurora :: { part: BasePart, beams: { { beam: Beam, base: number, phase: number, wide: boolean } } }
	local show = math.clamp((n - 0.3) / 0.5, 0, 1)
	if show == 0 and not a.beams[1].beam.Enabled then
		return -- day: already off, nothing to move
	end
	local cam = workspace.CurrentCamera
	if cam then
		a.part.CFrame = CFrame.new(cam.CFrame.Position.X, 0, cam.CFrame.Position.Z)
	end
	for _, r in a.beams do
		r.beam.Enabled = show > 0
		if show > 0 then
			-- fades in at the ends, breathes slowly in the middle
			local breathe = 0.5 + 0.5 * math.sin(t * 0.21 + r.phase)
			local mid = 1 - (1 - r.base) * show * (0.65 + 0.35 * breathe)
			r.beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.2, mid),
				NumberSequenceKeypoint.new(0.55, math.min(1, mid + 0.06)),
				NumberSequenceKeypoint.new(0.8, mid),
				NumberSequenceKeypoint.new(1, 1),
			})
			r.beam.CurveSize0 = 180 * math.sin(t * 0.13 + r.phase)
			r.beam.CurveSize1 = -150 * math.sin(t * 0.11 + r.phase * 1.3)
		end
	end
end

local function applySky(n: number)
	local s = getSky()
	-- in 8 steps: each change of StarCount makes the stars anew, so not on every small change of the light
	local stars = math.floor(Config.DayNight.Stars * math.floor(math.clamp((n - 0.15) / 0.7, 0, 1) * 8 + 0.5) / 8)
	if s.StarCount ~= stars then
		s.StarCount = stars
	end
	s.CelestialBodiesShown = true
	s.MoonAngularSize = 14
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmo then
		atmo.Haze = DAY_HAZE + (NIGHT_HAZE - DAY_HAZE) * n
		atmo.Density = DAY_DENSITY + (NIGHT_DENSITY - DAY_DENSITY) * n
	end
end

local function lampDayLevel(part: Instance?): number?
	if part and CollectionService:HasTag(part, "Lamp") then
		return tonumber(part:GetAttribute("DayLevel")) or 0
	end
	return nil
end

-- lights further than this from the camera are switched off on this screen (their glowing parts still glow; the
-- light itself only reaches a few studs, so nobody sees the difference, and the renderer has fewer lights to do)
local LIGHT_NEAR = 320
local far: { [Instance]: boolean } = {}

local function applyLight(light: Instance, n: number)
	if not light:IsA("Light") then
		return
	end
	local base = tonumber(light:GetAttribute("Base")) or 1
	local level = DayCycle.level(n, lampDayLevel(light.Parent) or OTHER_LIGHTS_BY_DAY)
	light.Brightness = base * level
	light.Enabled = level > 0.02 and not far[light]
end

-- once a second: which lights are far away now (only those that changed are touched)
local function cullLights()
	local cam = workspace.CurrentCamera
	if not cam or night < 0 then
		return
	end
	local eye = cam.CFrame.Position
	for _, light in CollectionService:GetTagged("NightLight") do
		local holder = light.Parent
		if holder and holder:IsA("BasePart") then
			local isFar = (holder.Position - eye).Magnitude > LIGHT_NEAR
			if (far[light] == true) ~= isFar then
				far[light] = if isFar then true else nil
				applyLight(light, night)
			end
		end
	end
	for light in far do
		if not light.Parent then
			far[light] = nil
		end
	end
end

local function applyLamp(part: Instance, n: number)
	if not part:IsA("BasePart") then
		return
	end
	if (tonumber(part:GetAttribute("DayLevel")) or 0) > 0 then
		return -- stays glowing by day (only its light dims)
	end
	part.Material = if n > 0.35 then Enum.Material.Neon else Enum.Material.SmoothPlastic
end

local function applyAll(n: number)
	night = n
	Lighting.Brightness = DAY.brightness + (NIGHT.brightness - DAY.brightness) * n
	Lighting.Ambient = DAY.ambient:Lerp(NIGHT.ambient, n)
	Lighting.OutdoorAmbient = DAY.outdoor:Lerp(NIGHT.outdoor, n)
	for _, light in CollectionService:GetTagged("NightLight") do
		applyLight(light, n)
	end
	for _, part in CollectionService:GetTagged("Lamp") do
		applyLamp(part, n)
	end
	applySky(n)
end

function DayNight.start()
	if not Config.DayNight.Enabled then
		return
	end
	CollectionService:GetInstanceAddedSignal("NightLight"):Connect(function(light)
		if night >= 0 then
			applyLight(light, night)
		end
	end)
	CollectionService:GetInstanceAddedSignal("Lamp"):Connect(function(part)
		if night >= 0 then
			applyLamp(part, night)
		end
	end)
	RunService.Heartbeat:Connect(function()
		local clock = DayCycle.clockAt(workspace:GetServerTimeNow(), Config.DayNight.CycleMinutes)
		Lighting.ClockTime = clock
		local n = DayCycle.night(clock)
		-- re-light only when it has changed enough (dawn and dusk), not every frame
		if night < 0 or math.abs(n - night) >= 0.02 or ((n == 0 or n == 1) and n ~= night) then
			applyAll(n)
		end
	end)
	-- the aurora moves slowly: 10 steps a second is plenty; far lights are checked once a second
	task.spawn(function()
		local count = 0
		while true do
			stepAurora(math.max(night, 0), os.clock())
			count += 1
			if count % 10 == 0 then
				cullLights()
			end
			task.wait(0.1)
		end
	end)
end

return DayNight
