--!strict
-- Builds the shared world in code: lighting, ground, the central plaza with the spawn,
-- the link kiosk, the converter, three mini-game queue pads and paths out to the plots.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Parent.Builders.Kit)
local C = Kit.C

local Hub = {}

Hub.PlotRadius = 180
Hub.PlotCount = 8
Hub.PlazaRadius = 40

export type Built = {
	folder: Folder,
	spawn: SpawnLocation,
	linkPrompt: ProximityPrompt,
	convertPrompt: ProximityPrompt,
	buildPrompt: ProximityPrompt,
	queuePads: { [string]: { pad: BasePart, prompt: ProximityPrompt, label: TextLabel } },
}

local function dir(deg: number): Vector3
	local a = math.rad(deg)
	return Vector3.new(math.sin(a), 0, math.cos(a))
end

function Hub.plotCFrame(index: number): CFrame
	local pos = dir((index - 1) * 360 / Hub.PlotCount) * Hub.PlotRadius
	return CFrame.lookAt(pos, Vector3.zero)
end

local function setupLighting()
	Lighting.ClockTime = 18.4
	Lighting.Brightness = 2.2
	Lighting.Ambient = Color3.fromRGB(46, 58, 96)
	Lighting.OutdoorAmbient = Color3.fromRGB(70, 86, 140)
	Lighting.EnvironmentDiffuseScale = 0.4
	Lighting.EnvironmentSpecularScale = 0.4
	Lighting.GlobalShadows = true
	for _, child in Lighting:GetChildren() do
		if child:IsA("Atmosphere") or child:IsA("BloomEffect") or child:IsA("ColorCorrectionEffect") then
			child:Destroy()
		end
	end
	local atmo = Instance.new("Atmosphere")
	atmo.Density = 0.32
	atmo.Offset = 0.2
	atmo.Color = Color3.fromRGB(96, 120, 190)
	atmo.Decay = Color3.fromRGB(30, 40, 90)
	atmo.Glare = 0.2
	atmo.Haze = 1.6
	atmo.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.6
	bloom.Size = 28
	bloom.Threshold = 1.6
	bloom.Parent = Lighting
	local cc = Instance.new("ColorCorrectionEffect")
	cc.TintColor = Color3.fromRGB(225, 232, 255)
	cc.Saturation = 0.05
	cc.Contrast = 0.08
	cc.Parent = Lighting
end

local function prompt(parent: BasePart, action: string, object: string, key: Enum.KeyCode?): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object
	p.KeyboardKeyCode = key or Enum.KeyCode.E
	p.MaxActivationDistance = 12
	p.RequiresLineOfSight = false
	p.Parent = parent
	return p
end

local function kiosk(folder: Instance, cf: CFrame, title: string, color: Color3): BasePart
	local m = Kit.model(title .. "Kiosk", folder)
	Kit.block(m, Vector3.new(6, 1, 4), cf * CFrame.new(0, 0.5, 0), C.Stone)
	Kit.block(m, Vector3.new(4, 6, 2.4), cf * CFrame.new(0, 4, 0.4), C.Navy)
	Kit.wedge(m, Vector3.new(4, 1.4, 1.6), cf * CFrame.new(0, 1.7, -1.6), C.Royal)
	local screen = Kit.glow(Kit.block(m, Vector3.new(3.4, 2.6, 0.2), cf * CFrame.new(0, 5, -0.85), color), color, 14)
	Kit.label(screen, title, Enum.NormalId.Front, C.Night)
	Kit.block(m, Vector3.new(4.6, 0.6, 3), cf * CFrame.new(0, 7.3, 0.4), color)
	return screen
end

function Hub.build(): Built
	setupLighting()
	local old = workspace:FindFirstChild("Baseplate")
	if old then
		old:Destroy() -- the template's baseplate; our ground replaces it
	end
	local folder = Instance.new("Folder")
	folder.Name = "Hub"
	folder.Parent = workspace

	-- ground and the void floor
	-- top at -1: plot slabs, paths and the plaza ring stand a full stud above it, never a thin sliver
	-- (a 0.1-stud edge shimmers as the camera moves)
	local ground = Kit.block(folder, Vector3.new(800, 4, 800), CFrame.new(0, -3, 0), C.Grass)
	ground.Name = "Ground"

	-- plaza
	local plaza = Kit.model("Plaza", folder)
	-- each ring sits ON the one below (tops at 0.2 / 0.5 / 0.8) instead of all starting at the same height a
	-- hair apart: 0.1-stud gaps between big faces flicker (z-fighting) when the camera moves
	Kit.cylinder(plaza, 1.2, Hub.PlazaRadius * 2, CFrame.new(0, -0.4, 0), C.Stone)
	Kit.cylinder(plaza, 0.3, Hub.PlazaRadius * 2 - 6, CFrame.new(0, 0.35, 0), C.Deep)
	Kit.cylinder(plaza, 0.3, 26, CFrame.new(0, 0.65, 0), C.Royal)
	for i = 0, 15 do
		local d = dir(i * 22.5)
		Kit.glow(Kit.block(plaza, Vector3.new(0.6, 0.2, 6), CFrame.lookAt(d * (Hub.PlazaRadius - 6), d * 100) * CFrame.new(0, 0.6, 0), C.Glow))
	end

	-- spawn in the middle, under a crest
	local spawn = Instance.new("SpawnLocation")
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.CFrame = CFrame.new(0, 1.3, 0) -- sits on the royal ring (top 0.8)
	spawn.Anchored = true
	spawn.Color = C.Navy
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Parent = folder
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then
		decal:Destroy()
	end
	-- crest: a floating open book above the spawn
	local crest = Kit.model("Crest", folder)
	Kit.cylinder(crest, 1, 3, CFrame.new(0, 14, 0), C.Gold)
	Kit.block(crest, Vector3.new(4, 0.4, 5), CFrame.new(-1.9, 16, 0) * CFrame.Angles(0, 0, math.rad(12)), C.White)
	Kit.block(crest, Vector3.new(4, 0.4, 5), CFrame.new(1.9, 16, 0) * CFrame.Angles(0, 0, math.rad(-12)), C.White)
	Kit.glow(Kit.ball(crest, 1.6, CFrame.new(0, 18.4, 0), C.Gold), C.Gold, 40, 1.5)
	crest:SetAttribute("Float", true)

	-- paths to each plot
	for i = 1, Hub.PlotCount do
		local d = dir((i - 1) * 360 / Hub.PlotCount)
		local from = d * Hub.PlazaRadius
		local to = d * (Hub.PlotRadius - 50)
		local mid = (from + to) / 2
		local len = (to - from).Magnitude
		Kit.block(folder, Vector3.new(8, 1.1, len), CFrame.lookAt(mid, to) * CFrame.new(0, -0.45, 0), C.Stone)
		for t = 8, len - 4, 12 do
			local p = from + d * t
			for _, side in { -1, 1 } do
				local cf = CFrame.lookAt(p, p + d) * CFrame.new(side * 6, 0, 0)
				Kit.cylinder(folder, 6, 0.4, cf * CFrame.new(0, 3, 0), C.Navy)
				Kit.glow(Kit.ball(folder, 1, cf * CFrame.new(0, 6.4, 0), C.Glow), C.Glow, 12)
			end
		end
	end

	-- trees scattered between the plots
	local rng = Random.new(11)
	local function onAPlot(pos: Vector3): boolean
		for i = 1, Hub.PlotCount do
			local p = Hub.plotCFrame(i):PointToObjectSpace(pos)
			if math.abs(p.X) < 58 and math.abs(p.Z) < 62 then
				return true
			end
		end
		return false
	end
	for i = 1, Hub.PlotCount do
		local base = (i - 0.5) * 360 / Hub.PlotCount
		local placed, tries = 0, 0
		while placed < 5 and tries < 40 do
			tries += 1
			local pos = dir(base + rng:NextNumber(-10, 10)) * rng:NextNumber(70, 290)
			if not onAPlot(pos) then
				Kit.tree(folder, CFrame.new(pos + Vector3.new(0, -1, 0)), rng:NextNumber(1.2, 2.2))
				placed += 1
			end
		end
	end

	-- kiosks facing the spawn: link, build menu and converter
	local linkScreen = kiosk(folder, CFrame.lookAt(dir(200) * 24, Vector3.zero), "LINK", C.Glow)
	local convertScreen = kiosk(folder, CFrame.lookAt(dir(160) * 24, Vector3.zero), "CONVERT", C.Token)
	local buildScreen = kiosk(folder, CFrame.lookAt(dir(180) * 30, Vector3.zero), "BUILD", C.Gold)

	-- mini-game pads on the other side
	local pads = {}
	for i, mode in Config.MiniGames.ModeOrder do
		local d = dir(-25 + (i - 1) * 25)
		local cf = CFrame.lookAt(d * 26, Vector3.zero)
		local pad = Kit.glow(Kit.cylinder(folder, 0.3, 9, cf * CFrame.new(0, 0.95, 0), C.Sky), C.Sky, 16)
		Kit.cylinder(folder, 0.3, 10.5, cf * CFrame.new(0, 0.65, 0), C.Navy)
		local sign = Kit.block(folder, Vector3.new(7, 2.8, 0.4), cf * CFrame.new(0, 7.5, 5), C.Navy)
		Kit.block(folder, Vector3.new(0.5, 6, 0.5), cf * CFrame.new(0, 3, 5), C.Navy)
		local label = Kit.label(sign, Config.MiniGames.Modes[mode].Label, Enum.NormalId.Front, C.Gold)
		local p = prompt(pad, "Join queue", Config.MiniGames.Modes[mode].Label)
		p.HoldDuration = 0
		pads[mode] = { pad = pad, prompt = p, label = label }
	end

	Kit.unfight(folder)
	return {
		folder = folder,
		spawn = spawn,
		linkPrompt = prompt(linkScreen, "Link account", "Link kiosk"),
		convertPrompt = prompt(convertScreen, "Convert tokens", "Converter"),
		buildPrompt = prompt(buildScreen, "Open build menu", "Builders"),
		queuePads = pads,
	}
end

return Hub
