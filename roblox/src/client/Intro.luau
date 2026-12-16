--!strict
-- The first-join experience, once per player (the server saves it: settings.introSeen / "IntroDone"):
--   1. Cinematic over the intro track (Config.Sounds.Music.Intro, 1:52.86), on a fixed timeline
--      (Config.Cinematic, Shared/CinematicTiming): fade up from black, a wide aerial, then a fly-past of what the
--      tutorial will explain (the player's plot, the mini-game arenas, the 1v1 pad), on into a swoop onto the
--      plaza, the gold "Welcome to Bloxy's Academy" popping in with "The comeback starts now" over a slow orbit,
--      a second fly-past (the book, the kiosks, the match pads), "Your story starts here..." as the camera cranes
--      away, then to black and the bars open onto the tutorial. Everything is driven every frame from the track's
--      own position, so it stays on the music.
--   2. A tutorial, card by card, each with a camera shot: your school (the first build is free but takes time), how
--      right answers cut build time, every mini-game with a look at its arena (the still copies in the sky,
--      World/ArenaGallery), and the 1v1 pad. Each card's Next unlocks after a short beat (Config.Cinematic.Unlock).
--      The intro track keeps playing (looped, a little quieter) until the tutorial ends, then fades into the
--      day/night music.
-- During the cinematic the HUD, toasts, chat, player list, backpack and proximity prompts (the book's prompt sits
-- over the spawn) are hidden; the chat comes back for the tutorial, the rest when it ends.
-- "Skip" is always there (during the cinematic it skips the tutorial too). Nothing here touches coins or tokens:
-- the free first build is the server's rule.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")

local Catalog = require(ReplicatedStorage.Shared.MiniGameCatalog)
local CinematicTiming = require(ReplicatedStorage.Shared.CinematicTiming)
local Config = require(ReplicatedStorage.Shared.Config)
local ClientState = require(script.Parent.ClientState)
local Audio = require(script.Parent.Audio)
local UI = require(script.Parent.UI.Kit)

local Intro = {}

local player = Players.LocalPlayer
local started = false
local skipped = false

local function tween(obj: Instance, seconds: number, props: { [string]: any }, style: Enum.EasingStyle?, dir: Enum.EasingDirection?): Tween
	local t = TweenService:Create(obj, TweenInfo.new(seconds, style or Enum.EasingStyle.Sine, dir or Enum.EasingDirection.InOut), props)
	t:Play()
	return t
end

local function controls(on: boolean)
	pcall(function()
		local module = (player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 5)) :: ModuleScript?
		if module then
			local c = (require(module) :: any):GetControls()
			if on then
				c:Enable()
			else
				c:Disable()
			end
		end
	end)
end

-- What gets hidden while the intro is on screen. Each hide remembers how to put things back, in two groups:
-- "chat" comes back when the tutorial starts, "rest" when the intro ends. Only what was showing is restored.
local restore: { [string]: { () -> () } } = { chat = {}, rest = {} }
local watching: RBXScriptConnection? = nil

local function hideScreen(gui: ScreenGui)
	local playerGui = player:WaitForChild("PlayerGui")
	local function hideGui(g: Instance)
		if g:IsA("ScreenGui") and g ~= gui and g.Enabled then
			g.Enabled = false
			table.insert(restore.rest, function()
				if g.Parent then
					g.Enabled = true
				end
			end)
		end
	end
	-- the HUD, panels and toasts (and any game screen that turns up meanwhile)
	for _, g in playerGui:GetChildren() do
		hideGui(g)
	end
	watching = playerGui.ChildAdded:Connect(hideGui)
	for _, kind in { Enum.CoreGuiType.Chat, Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Backpack } do
		local ok, was = pcall(function()
			return StarterGui:GetCoreGuiEnabled(kind)
		end)
		if ok and was then
			pcall(function()
				StarterGui:SetCoreGuiEnabled(kind, false)
			end)
			table.insert(if kind == Enum.CoreGuiType.Chat then restore.chat else restore.rest, function()
				pcall(function()
					StarterGui:SetCoreGuiEnabled(kind, true)
				end)
			end)
		end
	end
	-- the chat window, its input bar and chat bubbles (TextChatService)
	for _, class in { "ChatWindowConfiguration", "ChatInputBarConfiguration", "BubbleChatConfiguration" } do
		local c = TextChatService:FindFirstChildOfClass(class) :: any
		if c and c.Enabled then
			c.Enabled = false
			table.insert(restore.chat, function()
				c.Enabled = true
			end)
		end
	end
	-- proximity prompts: the "Book of Knowledge and Comeback" prompt over the spawn covered the title
	if ProximityPromptService.Enabled then
		ProximityPromptService.Enabled = false
		table.insert(restore.rest, function()
			ProximityPromptService.Enabled = true
		end)
	end
end

local function showAgain(group: string)
	if group == "rest" and watching then
		watching:Disconnect()
		watching = nil
	end
	for _, f in restore[group] do
		f()
	end
	restore[group] = {}
end

-- where the tutorial's camera looks at something the server points at (plot, pad, arena); nil if there is none
local function target(where: string): CFrame?
	local r = ClientState.invoke("IntroLook", where)
	if not r.ok or typeof(r.focus) ~= "CFrame" then
		return nil
	end
	local focus = (r.focus :: CFrame).Position
	local size = tonumber(r.size) or 60
	-- from the hub side, raised, far enough to see the whole thing
	local away = Vector3.new(focus.X, 0, focus.Z)
	local back = if away.Magnitude > 1 then -away.Unit else Vector3.new(0, 0, 1)
	if where ~= "plot" and where ~= "pad" then
		back = Vector3.new(0.35, 0, 1).Unit -- the gallery arenas sit in a row along X
	end
	local from = focus + back * size * 0.85 + Vector3.new(0, size * 0.55, 0)
	return CFrame.lookAt(from, focus)
end

local function shot(camera: Camera, where: string, seconds: number)
	local cf = target(where)
	if cf then
		tween(camera, seconds, { CFrame = cf })
	end
end

local function play(gui: ScreenGui)
	local C = Config.Cinematic
	local ramp = CinematicTiming.ramp
	local camera = workspace.CurrentCamera
	local oldType = camera.CameraType
	hideScreen(gui)
	controls(false)
	camera.CameraType = Enum.CameraType.Scriptable
	local problem = CinematicTiming.problem()
	if problem then
		warn("[Intro] Config.Cinematic: " .. problem)
	end

	-- the layers: black (fades), the words, the bars on top
	local root = UI.new("Frame", { Parent = gui, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
	local black = UI.new("Frame", { Parent = root, BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 1 })
	local flash = UI.new("Frame", { Parent = root, BackgroundColor3 = Color3.fromRGB(255, 244, 200), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2 })
	local top = UI.new("Frame", { Parent = root, BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), ZIndex = 4 })
	local bottom = UI.new("Frame", { Parent = root, BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 0), ZIndex = 4 })
	local function words(text: string, font: Enum.Font, size: number, color: Color3, y: number, z: number?): TextLabel
		local l = UI.text({ Parent = root, Text = text, Font = font, TextSize = size, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, y), Size = UDim2.new(0.9, 0, 0, size + 16), TextTransparency = 1, ZIndex = z or 3 })
		l:SetAttribute("NoTheme", true)
		return l
	end
	local gold = Color3.fromRGB(250, 204, 21)
	-- the title's glow: a soft, bigger copy behind it that blooms and settles when it pops
	local glow = words("Welcome to Bloxy's Academy", UI.F.Title, 64, Color3.fromRGB(255, 236, 150), 0.42, 2)
	local glowScale = UI.new("UIScale", { Parent = glow, Scale = 1 })
	local title = words("Welcome to Bloxy's Academy", UI.F.Title, 64, gold, 0.42)
	local titleScale = UI.new("UIScale", { Parent = title, Scale = 0.6 })
	local titleStroke = UI.stroke(Color3.fromRGB(66, 32, 6), 3)
	titleStroke.Parent = title
	titleStroke.Transparency = 1
	local sub = words("The comeback starts now", UI.F.Bold, 30, Color3.new(1, 1, 1), 0.52)
	local story = words("", UI.F.Title, 40, Color3.new(1, 1, 1), 0.5)
	story.TextTransparency = 0
	for _, f in { black, flash, top, bottom } do
		f:SetAttribute("NoTheme", true)
	end
	local skip = UI.button("Skip", Color3.fromRGB(30, 30, 40), function()
		skipped = true
	end, { Parent = root, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -24), Size = UDim2.fromOffset(110, 40), ZIndex = 6 })

	-- 1. the cinematic. Wait (on black) for the track to load; without it the same timeline runs in silence,
	-- faster (Config.Cinematic.FallbackSpeed).
	local track = Audio.introSound()
	local length: number? = nil
	if track then
		local waited = os.clock()
		while not track.IsLoaded and os.clock() - waited < C.LoadWait and not skipped do
			task.wait(0.1)
		end
		if track.IsLoaded and track.TimeLength > 1 then
			length = track.TimeLength
		end
	end
	if not length and not skipped then
		warn("[Intro] The intro music didn't load: running the cinematic without it.")
	elseif math.abs((length :: number) - C.TrackSeconds) > 1 then
		warn(string.format("[Intro] The intro track is %.2f s but Config.Cinematic was timed for %.2f s.", length :: number, C.TrackSeconds))
	end
	-- the fly-past spots: 12-31 s the player's plot (or a sample one), the arena row, the 1v1 pad; 68-81 s the book,
	-- the kiosks, the match pads
	local spots: { [string]: CinematicTiming.Spot? } = {}
	local r = ClientState.invoke("IntroLook", "tour")
	if r.ok then
		for _, name in { "plot", "arenas", "pad", "book", "kiosks", "match" } do
			local d = r[name]
			if type(d) == "table" and typeof(d.from) == "Vector3" and typeof(d.to) == "Vector3" and tonumber(d.size) then
				local a, b = d.from :: Vector3, d.to :: Vector3
				spots[name] = { from = { x = a.X, y = a.Y, z = a.Z }, to = { x = b.X, y = b.Y, z = b.Z }, size = tonumber(d.size) :: number }
			end
		end
	end
	local tour = CinematicTiming.tour(spots)
	local clock = CinematicTiming.clock(length)
	Audio.cinematic(true) -- hush the background music, start the track from the top (looped)

	local line = "Your story starts here..."
	local popped = false
	local nextShot: CFrame? = nil -- the tutorial's first shot, fetched before the cut
	local fetching = false
	local finished = false
	local function frame(t: number)
		-- the camera tours until the scene is black, then cuts to the tutorial's first shot
		if t < C.BarsOutAt then
			local x, y, z, lx, ly, lz = CinematicTiming.camera(t, tour)
			camera.CFrame = CFrame.lookAt(Vector3.new(x, y, z), Vector3.new(lx, ly, lz))
		elseif nextShot then
			camera.CFrame = nextShot
			nextShot = nil
		end
		-- black: up from it at the start, down into it at BlackAt, up again on the tutorial
		local dark = if t < C.BlackAt then 1 - ramp(t, 0, C.FadeIn) elseif t < C.BarsOutAt then ramp(t, C.BlackAt, C.BarsOutAt) else 1 - ramp(t, C.BarsOutAt, C.End)
		black.BackgroundTransparency = 1 - math.max(dark, CinematicTiming.dip(t, tour)) -- and quick dips between fly-past spots
		-- the bars: in over the fade-in, out from BarsOutAt
		local bars = 0.11 * ramp(t, 0, C.FadeIn) * (1 - ramp(t, C.BarsOutAt, C.End))
		top.Size = UDim2.new(1, 0, bars, 0)
		bottom.Size = UDim2.new(1, 0, bars, 0)
		-- the titles
		if t >= C.TitleAt and not popped then
			popped = true
			tween(titleScale, 0.7, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			glowScale.Scale = 1
			glow.TextTransparency = 0.35
			tween(glowScale, 1.6, { Scale = 1.18 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			tween(glow, 1.6, { TextTransparency = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			flash.BackgroundTransparency = 0.7
			tween(flash, 0.8, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
		local titlesOut = ramp(t, C.TitlesOutAt, C.TitlesOutAt + C.TitlesOutSeconds)
		title.TextTransparency = math.max(1 - ramp(t, C.TitleAt, C.TitleAt + 0.35), titlesOut)
		titleStroke.Transparency = title.TextTransparency
		if popped and titlesOut > 0 then
			glow.TextTransparency = math.max(0.85, titlesOut)
		end
		sub.TextTransparency = math.max(1 - ramp(t, C.SubtitleAt, C.SubtitleAt + 1), titlesOut)
		-- the story line, typed out, then fading with the scene
		story.Text = string.sub(line, 1, math.floor(#line * ramp(t, C.StoryAt, C.StoryAt + C.TypeSeconds) + 0.5))
		story.TextTransparency = ramp(t, C.BlackAt, C.BarsOutAt)
		-- fetch the tutorial's first shot (the player's plot) while the scene goes dark
		if t >= C.BlackAt and not fetching then
			fetching = true
			task.spawn(function()
				nextShot = target("plot")
			end)
		end
		-- the music settles a little for the tutorial
		if t >= C.BarsOutAt and not finished then
			finished = true
			Audio.introLevel(C.TutorialVolume, 4)
		end
	end
	local last = os.clock()
	while not skipped do
		local now = os.clock()
		local pos = if track and length and track.IsPlaying then track.TimePosition else nil
		local t = CinematicTiming.tick(clock, now - last, pos)
		last = now
		frame(math.min(t, C.End))
		if t >= C.End then
			break
		end
		RunService.RenderStepped:Wait()
	end
	if not length then
		Audio.cinematic(false) -- no intro music: the day/night music carries the tutorial
	end

	-- 2. the tutorial: one card per step; Next unlocks after each card's beat, Skip tutorial ends it
	if not skipped then
		skip.Text = "Skip tutorial"
		skip.Size = UDim2.fromOffset(150, 40)
		showAgain("chat")
		for _, l in { title, sub, story, glow } do
			l.Visible = false
		end
		local card = UI.new("Frame", {
			Parent = root,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -28),
			Size = UDim2.new(0, 640, 0, 150),
			BackgroundColor3 = UI.C.Night,
			BackgroundTransparency = 0.08,
			ZIndex = 5,
		}, { UI.corner(14), UI.stroke(UI.C.Gold, 2), UI.pad(16) })
		local head = UI.text({ Parent = card, Text = "", Font = UI.F.Title, TextSize = 24, TextColor3 = UI.C.Gold, Size = UDim2.new(1, 0, 0, 28), ZIndex = 5 })
		local body = UI.text({ Parent = card, Text = "", TextSize = 17, TextColor3 = UI.C.White, Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, -120, 0, 80), TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 5 })
		local unlocked = false
		local nextPressed = false
		local nextButton = UI.button("Next", UI.C.Gold, function()
			if unlocked then
				nextPressed = true
			end
		end, { Parent = card, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(100, 38), TextColor3 = UI.C.Night, ZIndex = 5 })
		local function step(kind: string, heading: string, text: string, where: string?)
			if skipped then
				return
			end
			head.Text, body.Text = heading, text
			if where then
				task.spawn(shot, camera, where, 2.2)
			end
			-- Next waits a beat, counting down, so each card gets read
			unlocked, nextPressed = false, false
			local opensAt = os.clock() + CinematicTiming.unlock(kind)
			nextButton.BackgroundColor3 = Color3.fromRGB(90, 90, 105)
			nextButton.TextColor3 = Color3.fromRGB(200, 200, 210)
			while not skipped and os.clock() < opensAt do
				nextButton.Text = "Next " .. math.ceil(opensAt - os.clock())
				task.wait(0.1)
			end
			unlocked = true
			nextButton.Text = "Next"
			nextButton.BackgroundColor3 = UI.C.Gold
			nextButton.TextColor3 = UI.C.Night
			while not nextPressed and not skipped do
				task.wait(0.05)
			end
		end
		-- the first card's shot is already on screen (the cut at BarsOutAt)
		step("School", "Your school", "This plot is yours. Build your academy piece by piece from the Build menu. Your first build is free, but every build takes time to finish.", nil)
		step("Build", "Answer to build faster", "While something is building, open Build and answer revision questions from your own subjects. Every right answer cuts the build timer, up to half of it.", "plot")
		for i, g in Catalog.List do
			step("Game", string.format("Mini-game %d of %d: %s", i, #Catalog.List, g.label), g.blurb .. " Each game starts with a question round: right answers win you better gear.", g.id)
		end
		step("Pad", "The 1v1 pad", "Step on the 1v1 pad in the plaza, choose your subjects or even chapters, and duel someone who picked the same.", "pad")
		step("Ready", "Ready?", "That's everything. Your story starts here: good luck!", nil)
		tween(card, 0.4, { BackgroundTransparency = 1 })
	end

	-- back to the game: the intro music fades into the day/night music
	Audio.cinematic(false, if skipped then 0.8 else C.FadeSeconds)
	tween(top, 0.8, { Size = UDim2.new(1, 0, 0, 0) })
	tween(bottom, 0.8, { Size = UDim2.new(1, 0, 0, 0) })
	tween(black, 0.4, { BackgroundTransparency = 1 })
	task.wait(0.8)
	root:Destroy()
	camera.CameraType = if oldType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else oldType
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		camera.CameraSubject = hum
	end
	controls(true)
	showAgain("chat")
	showAgain("rest")
	ClientState.invoke("IntroDone")
end

-- call after the state listeners are set up: plays once the server says this player hasn't seen it
function Intro.start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Intro"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 50
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")
	local function check(state: { [string]: any })
		local s = state.settings
		if started or not s or s.loaded ~= true or s.introSeen == true then
			return
		end
		if player:GetAttribute("InMatch") == true then
			return
		end
		started = true
		task.spawn(function()
			if not player.Character then
				player.CharacterAdded:Wait()
			end
			RunService.RenderStepped:Wait()
			play(gui)
		end)
	end
	ClientState.onChange(check)
	check(ClientState.data)
end

return Intro
