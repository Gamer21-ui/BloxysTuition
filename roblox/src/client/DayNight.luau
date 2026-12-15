--!strict
-- Day and night on each player's screen (nothing is sent over the network): the clock follows the shared server
-- time (Shared/DayCycle, Config.DayNight.CycleMinutes). Lamps (tag "Lamp") are off by day and glow at night; every
-- other light made by Kit.glow (tag "NightLight") dims to 30% by day. The book's light keeps glowing by day, dimmer.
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

local function lampDayLevel(part: Instance?): number?
	if part and CollectionService:HasTag(part, "Lamp") then
		return tonumber(part:GetAttribute("DayLevel")) or 0
	end
	return nil
end

local function applyLight(light: Instance, n: number)
	if not light:IsA("Light") then
		return
	end
	local base = tonumber(light:GetAttribute("Base")) or 1
	local level = DayCycle.level(n, lampDayLevel(light.Parent) or OTHER_LIGHTS_BY_DAY)
	light.Brightness = base * level
	light.Enabled = level > 0.02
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
end

return DayNight
