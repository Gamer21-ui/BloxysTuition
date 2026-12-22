--!strict
-- Builds the shared world in code: lighting, ground, the central plaza with the spawn,
-- the link kiosk, the converter, three mini-game queue pads and paths out to the plots.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Catalog = require(ReplicatedStorage.Shared.TycoonCatalog)
local HomeCatalog = require(ReplicatedStorage.Shared.HomeCatalog)
local Motivation = require(ReplicatedStorage.Shared.Motivation)
local Kit = require(script.Parent.Parent.Builders.Kit)
local DuelPad = require(script.Parent.Parent.Builders.DuelPad)
local C = Kit.C

local Hub = {}

-- 8 plots of PlotSize round the hub. PlotRadius keeps neighbouring plots about 30 studs apart at their nearest
-- corners (check this if PlotSize or PlotCount changes).
Hub.PlotSize = Catalog.PlotSize
Hub.PlotRadius = 550
Hub.PlotCount = 8
Hub.PlazaRadius = 40
-- where the plaza's features stand (degrees round the plaza, studs from the centre); the intro flies past them too
Hub.KioskAngles = { link = 200, build = 180, convert = 160 }
Hub.KioskRadius = { link = 24, build = 30, convert = 24 }
Hub.MatchPadAngles = { -25, 0, 25 } -- one per Config.MiniGames.ModeOrder entry, in order
Hub.MatchPadRadius = 26

export type Built = {
	folder: Folder,
	spawn: SpawnLocation,
	linkPrompt: ProximityPrompt,
	convertPrompt: ProximityPrompt,
	buildPrompt: ProximityPrompt,
	bookPrompt: ProximityPrompt,
	bookClick: ClickDetector,
	queuePads: { [string]: { pad: BasePart, prompt: ProximityPrompt, label: TextLabel } },
	boards: { [string]: Board }, -- "all" and "week" (LeaderboardService fills them in)
	duelPad: BasePart, -- the 1v1 pad's stage (DuelPadService)
	duelBoard: TextLabel, -- who is waiting on it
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

export type Board = { rows: { TextLabel }, footer: TextLabel }

-- A leaderboard: a framed screen on two posts. Rows are filled in by LeaderboardService.
local function board(folder: Instance, cf: CFrame, title: string, color: Color3): Board
	local m = Kit.model(title .. "Board", folder)
	local W, H = 12, 13
	Kit.block(m, Vector3.new(W + 3, 1, 3), cf * CFrame.new(0, 0.5, 0), C.Stone)
	for _, x in { -W / 2 - 0.6, W / 2 + 0.6 } do
		Kit.block(m, Vector3.new(1, H + 3, 1), cf * CFrame.new(x, (H + 3) / 2 + 1, 0.25), C.Navy) -- (back face clear of the frame's)
	end
	Kit.block(m, Vector3.new(W + 0.8, H + 0.8, 0.6), cf * CFrame.new(0, H / 2 + 3, 0.5), color)
	local screen = Kit.block(m, Vector3.new(W, H, 0.4), cf * CFrame.new(0, H / 2 + 3, 0.15), C.Night)
	Kit.lamp(Kit.glow(Kit.block(m, Vector3.new(W + 2.4, 0.6, 1.4), cf * CFrame.new(0, H + 4.1, 0.4), color), color, 12))
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = screen
	local function line(y: number, h: number, text: string, size: number, col: Color3, font: Enum.Font): TextLabel
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = UDim2.fromOffset(24, y)
		t.Size = UDim2.new(1, -48, 0, h)
		t.Text = text
		t.TextSize = size
		t.TextColor3 = col
		t.Font = font
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextTruncate = Enum.TextTruncate.AtEnd
		t.Parent = gui
		return t
	end
	local head = line(14, 56, title, 44, color, Enum.Font.GothamBlack)
	head.TextXAlignment = Enum.TextXAlignment.Center
	local rows = {}
	for i = 1, 10 do
		table.insert(rows, line(84 + (i - 1) * 38, 36, "", 26, if i <= 3 then C.Gold else C.Ice, Enum.Font.GothamBold))
	end
	local footer = line(H * 40 - 56, 40, "", 20, C.Glow, Enum.Font.Gotham)
	footer.TextXAlignment = Enum.TextXAlignment.Center
	return { rows = rows, footer = footer }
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

-- The Book of Knowledge and Comeback: an open book floating above the spawn, tilted so its pages face outward,
-- with the light of knowledge hovering over it. The client bobs both and slowly turns the book (Float/Spin
-- attributes, see client/Float.luau). Touching the light shows a motivational message (BookService).
local BOOK_AT = Vector3.new(0, 11, 0)
Hub.BookCentre = BOOK_AT
-- Page text is a SurfaceGui on the top (and, for the turning page, bottom) face. A top face's GUI runs along
-- the page's length (Z), so the text is turned 90 degrees to read across the page, left to right.
-- If it reads upside down in Studio, use -90.
local PAGE_TEXT_ROTATION = 90

-- a page's writing: wrapped, scaled to fit, padded so it stays inside the page
local function pageText(part: BasePart, face: Enum.NormalId, text: string)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Page" .. face.Name
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.2
	gui.MaxDistance = 120
	gui.Parent = part
	local t = Instance.new("TextLabel")
	t.Name = "Text"
	t.BackgroundTransparency = 1
	-- turned a quarter: the label is the page's width by its length, centred, then rotated to fill the face
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position = UDim2.fromScale(0.5, 0.5)
	t.Size = if math.abs(PAGE_TEXT_ROTATION) == 90
		then UDim2.fromOffset(part.Size.X * gui.PixelsPerStud, part.Size.Z * gui.PixelsPerStud)
		else UDim2.fromScale(1, 1)
	t.Rotation = PAGE_TEXT_ROTATION
	t.Text = text
	t.TextWrapped = true
	t.TextScaled = true
	t.Font = Enum.Font.PatrickHand
	t.TextColor3 = C.Deep
	t.Parent = gui
	local pad = Instance.new("UIPadding")
	for _, side in { "PaddingTop", "PaddingBottom", "PaddingLeft", "PaddingRight" } do
		(pad :: any)[side] = UDim.new(0, 16)
	end
	pad.Parent = t
	local size = Instance.new("UITextSizeConstraint")
	size.MaxTextSize = 30
	size.MinTextSize = 8
	size.Parent = t
end
local LIGHT_AT = Vector3.new(0, 16.5, 0)
local function buildBook(folder: Instance): (ProximityPrompt, ClickDetector)
	local book = Kit.model("Book", folder)
	-- tilted so the pages face +Z (the far edge is raised); the client turns the whole book slowly
	local base = CFrame.new(BOOK_AT) * CFrame.Angles(math.rad(22), 0, 0)
	for _, s in { -1, 1 } do
		-- each half slopes up from the spine (a shallow V, like a book lying open)
		local half = base * CFrame.Angles(0, 0, s * math.rad(10))
		Kit.block(book, Vector3.new(5.4, 0.3, 7.4), half * CFrame.new(s * 2.75, 0, 0), C.Royal) -- cover
		Kit.block(book, Vector3.new(0.3, 0.6, 7.6), half * CFrame.new(s * 5.35, 0.4, 0), C.Gold) -- cover edge trim (longer than the cover: no shared ends)
		local pages = Kit.block(book, Vector3.new(5, 0.7, 7), half * CFrame.new(s * 2.6, 0.5, 0), C.White) -- page block
		pages.Name = if s < 0 then "LeftPage" else "RightPage"
		pageText(pages, Enum.NormalId.Top, if s < 0 then "KNOWLEDGE" else "COMEBACK")
	end
	-- the turning page swings about the hinge (just above the spine), from resting on the right to the left.
	-- client/BookPages.luau moves it and writes on it; it starts resting on the right-hand pages.
	local hinge = Kit.block(book, Vector3.new(0.2, 0.2, 0.2), base * CFrame.new(0, 0.88, 0), C.White)
	hinge.Name = "Hinge"
	hinge.Transparency = 1
	local flip = Kit.block(book, Vector3.new(5, 0.06, 7), hinge.CFrame * CFrame.Angles(0, 0, math.rad(11)) * CFrame.new(2.6, 0.03, 0), C.White)
	flip.Name = "FlipPage"
	pageText(flip, Enum.NormalId.Top, "COMEBACK")
	pageText(flip, Enum.NormalId.Bottom, "")
	Kit.rod(book, 7.6, 0.7, base * CFrame.new(0, -0.05, 0) * CFrame.Angles(math.rad(90), 0, 0), C.Deep) -- spine
	for _, p in book:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false -- players spawn right underneath
		end
	end
	book.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	book:SetAttribute("Float", 0.5) -- bob height in studs
	book:SetAttribute("Spin", 10) -- degrees a second
	book:SetAttribute("Centre", BOOK_AT)

	local lightModel = Kit.model("KnowledgeLight", folder)
	-- the light of knowledge: always glowing, brighter at night (Kit.lamp day level 0.45, client/DayNight.luau)
	local orb = Kit.lamp(Kit.glow(Kit.ball(lightModel, 1.8, CFrame.new(LIGHT_AT), C.Gold), C.Gold, 40, 1.6), 0.45)
	local halo = Kit.glow(Kit.ball(lightModel, 3.2, CFrame.new(LIGHT_AT), C.Glow))
	halo.Transparency = 0.75
	local ring = Kit.glow(Kit.cylinder(lightModel, 0.15, 4.6, CFrame.new(LIGHT_AT), C.Gold))
	ring.Transparency = 0.55
	for _, p in lightModel:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
		end
	end
	lightModel.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	lightModel:SetAttribute("Float", 0.7)
	lightModel:SetAttribute("Phase", 1.6) -- bobs out of step with the book
	lightModel:SetAttribute("Centre", LIGHT_AT)

	local title = Instance.new("BillboardGui")
	title.Size = UDim2.fromOffset(320, 40)
	title.StudsOffset = Vector3.new(0, 3, 0)
	title.MaxDistance = 90
	title.LightInfluence = 0
	title.Parent = orb
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Text = Motivation.Title
	t.TextScaled = true
	t.Font = Enum.Font.GothamBlack
	t.TextColor3 = C.Gold
	t.TextStrokeTransparency = 0.4
	t.Parent = title

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Touch the light"
	prompt.ObjectText = Motivation.Title
	prompt.MaxActivationDistance = 22 -- the light floats about 12 studs above a player on the spawn
	prompt.RequiresLineOfSight = false
	prompt.Parent = orb
	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 60
	click.Parent = orb
	return prompt, click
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
	local reach = 2 * (Hub.PlotRadius + Hub.PlotSize) -- covers every plot with grass to spare
	local ground = Kit.block(folder, Vector3.new(reach, 4, reach), CFrame.new(0, -3, 0), C.Grass)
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
	local bookPrompt, bookClick = buildBook(folder)

	-- paths to each plot
	for i = 1, Hub.PlotCount do
		local d = dir((i - 1) * 360 / Hub.PlotCount)
		local from = d * Hub.PlazaRadius
		local to = d * (Hub.PlotRadius - Hub.PlotSize / 2)
		local mid = (from + to) / 2
		local len = (to - from).Magnitude
		-- as wide as the campus avenue it leads into at the plot gate
		Kit.block(folder, Vector3.new(14, 1.1, len), CFrame.lookAt(mid, to) * CFrame.new(0, -0.45, 0), C.Stone)
		-- lamps every 30 studs, alternating sides
		local n = 0
		for t = 10, len - 6, 30 do
			n += 1
			local p = from + d * t
			local side = if n % 2 == 0 then 1 else -1
			local cf = CFrame.lookAt(p, p + d) * CFrame.new(side * 9, 0, 0)
			Kit.cylinder(folder, 6, 0.4, cf * CFrame.new(0, 3, 0), C.Navy)
			Kit.lamp(Kit.glow(Kit.ball(folder, 1, cf * CFrame.new(0, 6.4, 0), C.Glow), C.Glow, 14))
		end
	end

	-- trees scattered between the plots
	local rng = Random.new(11)
	local function onAPlot(pos: Vector3): boolean
		for i = 1, Hub.PlotCount do
			local p = Hub.plotCFrame(i):PointToObjectSpace(pos)
			if math.abs(p.X) < Hub.PlotSize / 2 + 8 and math.abs(p.Z) < Hub.PlotSize / 2 + 12 then
				return true
			end
			-- the study flat outside the gate (HomeCatalog.Lot) and its path to the road
			local L = HomeCatalog.Lot
			if p.X > L.x - L.w / 2 - 8 and p.X < 12 and math.abs(p.Z - L.z) < L.d / 2 + 8 then
				return true
			end
		end
		return false
	end
	for i = 1, Hub.PlotCount do
		local base = (i - 0.5) * 360 / Hub.PlotCount
		local placed, tries = 0, 0
		while placed < 9 and tries < 80 do
			tries += 1
			local pos = dir(base + rng:NextNumber(-12, 12)) * rng:NextNumber(70, Hub.PlotRadius + Hub.PlotSize / 2)
			if not onAPlot(pos) then
				Kit.tree(folder, CFrame.new(pos + Vector3.new(0, -1, 0)), rng:NextNumber(1.2, 2.2))
				placed += 1
			end
		end
	end

	-- kiosks facing the spawn: link, build menu and converter
	local KA, KR = Hub.KioskAngles, Hub.KioskRadius
	local linkScreen = kiosk(folder, CFrame.lookAt(dir(KA.link) * KR.link, Vector3.zero), "LINK", C.Glow)
	local convertScreen = kiosk(folder, CFrame.lookAt(dir(KA.convert) * KR.convert, Vector3.zero), "CONVERT", C.Token)
	local buildScreen = kiosk(folder, CFrame.lookAt(dir(KA.build) * KR.build, Vector3.zero), "BUILD", C.Gold)

	-- mini-game pads on the other side
	local pads = {}
	for i, mode in Config.MiniGames.ModeOrder do
		local d = dir(Hub.MatchPadAngles[i] or (-25 + (i - 1) * 25))
		local cf = CFrame.lookAt(d * Hub.MatchPadRadius, Vector3.zero)
		local pad = Kit.glow(Kit.cylinder(folder, 0.3, 9, cf * CFrame.new(0, 0.95, 0), C.Sky), C.Sky, 16)
		Kit.cylinder(folder, 0.3, 10.5, cf * CFrame.new(0, 0.65, 0), C.Navy)
		local sign = Kit.block(folder, Vector3.new(7, 2.8, 0.4), cf * CFrame.new(0, 7.5, 5), C.Navy)
		Kit.block(folder, Vector3.new(0.5, 6, 0.5), cf * CFrame.new(0, 3, 5), C.Navy)
		local label = Kit.label(sign, Config.MiniGames.Modes[mode].Label, Enum.NormalId.Front, C.Gold)
		local p = prompt(pad, "Pick a game", Config.MiniGames.Modes[mode].Label)
		p.HoldDuration = 0
		pads[mode] = { pad = pad, prompt = p, label = label }
	end

	-- leaderboards, between the roads, facing the spawn
	local boards = {
		all = board(folder, CFrame.lookAt(dir(67.5) * 33, Vector3.zero), "ALL-TIME XP", C.Gold),
		week = board(folder, CFrame.lookAt(dir(292.5) * 33, Vector3.zero), "THIS WEEK", C.Sky),
	}

	-- the 1v1 pad, between two plot roads, its arch away from the spawn; a board over it says who is waiting
	local padModel = DuelPad(CFrame.lookAt(dir(Config.DuelPad.Angle) * Config.DuelPad.Distance, Vector3.zero) * CFrame.new(0, 0, 0))
	padModel.Parent = folder
	local duelPad = padModel:FindFirstChild("Pad") :: BasePart
	local bb = Instance.new("BillboardGui")
	bb.Name = "Waiting"
	bb.Size = UDim2.fromOffset(260, 110)
	bb.StudsOffset = Vector3.new(0, 7, 0)
	bb.MaxDistance = 70
	local duelBoard = Instance.new("TextLabel")
	duelBoard.BackgroundTransparency = 1
	duelBoard.Size = UDim2.fromScale(1, 1)
	duelBoard.Font = Enum.Font.GothamBold
	duelBoard.TextSize = 16
	duelBoard.TextColor3 = C.White
	duelBoard.TextStrokeTransparency = 0.4
	duelBoard.TextYAlignment = Enum.TextYAlignment.Bottom
	duelBoard.TextWrapped = true
	duelBoard.Text = ""
	duelBoard.Parent = bb
	bb.Parent = duelPad

	Kit.unfight(folder)
	return {
		folder = folder,
		spawn = spawn,
		linkPrompt = prompt(linkScreen, "Link account", "Link kiosk"),
		convertPrompt = prompt(convertScreen, "Convert tokens", "Converter"),
		buildPrompt = prompt(buildScreen, "Open build menu", "Builders"),
		bookPrompt = bookPrompt,
		bookClick = bookClick,
		queuePads = pads,
		boards = boards,
		duelPad = duelPad,
		duelBoard = duelBoard,
	}
end

return Hub
