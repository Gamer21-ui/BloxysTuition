--!strict
-- The first-join experience, once per player (the server saves it: settings.introSeen / "IntroDone"):
--   1. Cinematic: black bars, the camera drops slowly from the sky onto the academy, the big title
--      "Welcome to Bloxy's Academy" with "The comeback starts now", then "Your story starts here...",
--      over the Intro music (Config.Sounds.Music.Intro; the background music hushes). Timed to the track: its
--      length sets the timeline, its loudest hit (PlaybackLoudness) sets the big reveal, and the words and the
--      music fade out together (Shared/CinematicTiming, Config.Cinematic). Fallback timing if it doesn't load.
--   2. A short tutorial, card by card, each with a camera shot: your school (the first build is free but takes
--      time), how right answers cut build time, then every mini-game with a look at its arena (the still copies in
--      the sky, World/ArenaGallery), and the 1v1 pad.
-- "Skip" is always there. Nothing here touches coins or tokens: the free first build is the server's rule.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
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

local function tween(obj: Instance, seconds: number, props: { [string]: any }, style: Enum.EasingStyle?): Tween
	local t = TweenService:Create(obj, TweenInfo.new(seconds, style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), props)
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

-- a camera shot of something the server points at (plot, pad, arena), gliding there over `seconds`
local function shot(camera: Camera, where: string, seconds: number): boolean
	local r = ClientState.invoke("IntroLook", where)
	if not r.ok or typeof(r.focus) ~= "CFrame" then
		return false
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
	tween(camera, seconds, { CFrame = CFrame.lookAt(from, focus) })
	return true
end

local function play(gui: ScreenGui)
	local camera = workspace.CurrentCamera
	local oldType = camera.CameraType
	local mainGui = player:WaitForChild("PlayerGui"):FindFirstChild("Academy") :: ScreenGui?
	if mainGui then
		mainGui.Enabled = false
	end
	controls(false)
	camera.CameraType = Enum.CameraType.Scriptable

	-- the black bars and the words
	local root = UI.new("Frame", { Parent = gui, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
	local top = UI.new("Frame", { Parent = root, BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0) })
	local bottom = UI.new("Frame", { Parent = root, BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 0) })
	for _, f in { top, bottom } do
		f:SetAttribute("NoTheme", true)
	end
	local title = UI.text({ Parent = root, Text = "Welcome to Bloxy's Academy", Font = UI.F.Title, TextSize = 64, TextColor3 = Color3.fromRGB(250, 204, 21), TextXAlignment = Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.new(0.9, 0, 0, 80), TextTransparency = 1, TextStrokeTransparency = 1 })
	local sub = UI.text({ Parent = root, Text = "The comeback starts now", Font = UI.F.Bold, TextSize = 30, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.new(0.9, 0, 0, 40), TextTransparency = 1 })
	local story = UI.text({ Parent = root, Text = "", Font = UI.F.Title, TextSize = 40, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.9, 0, 0, 60) })
	for _, t in { title, sub, story } do
		t:SetAttribute("NoTheme", true)
	end
	UI.stroke(Color3.fromRGB(66, 32, 6), 3).Parent = title
	local skip = UI.button("Skip", Color3.fromRGB(30, 30, 40), function()
		skipped = true
	end, { Parent = root, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -24), Size = UDim2.fromOffset(110, 40), ZIndex = 5 })

	-- 1. the cinematic, timed to the intro music (Shared/CinematicTiming). Wait a moment for the track to load:
	-- with it, the timeline fits its length and the big reveal lands on its loudest hit; without it, the same
	-- steps run on the fallback timing (Config.Cinematic.FallbackSeconds), in silence.
	local C = Config.Cinematic
	local track = Audio.introSound()
	local length: number? = nil
	if track then
		local waited = os.clock()
		while not track.IsLoaded and os.clock() - waited < C.LoadWait and not skipped do
			task.wait(0.1)
		end
		if track.IsLoaded and track.TimeLength > 0 then
			length = track.TimeLength
		end
	end
	local plan = CinematicTiming.plan(length)
	local detector = CinematicTiming.detector(plan)
	if not plan.fromTrack then
		warn("[Intro] The intro music didn't load: using the fallback timing (" .. plan.length .. " s).")
	end
	Audio.cinematic(true) -- hush the background music, start the track from the top
	-- the cinematic's clock: the track's own position while it plays (a stall while it buffers can't put the
	-- shots out of step with the music), the wall clock otherwise; never runs backwards
	local t0 = os.clock()
	local last = 0
	local function now(): number
		local t = os.clock() - t0
		if plan.fromTrack and track and track.IsPlaying and track.TimePosition > 0 then
			t = track.TimePosition
		end
		last = math.max(last, t)
		return last
	end
	local function loudness(): number
		return if plan.fromTrack and track and track.IsPlaying then track.PlaybackLoudness else 0
	end
	local function untilT(target: number)
		while now() < target and not skipped do
			task.wait()
		end
	end

	local look = Vector3.new(0, 6, 0)
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 700, 320), look)
	tween(top, 1.2, { Size = UDim2.new(1, 0, 0.11, 0) })
	tween(bottom, 1.2, { Size = UDim2.new(1, 0, 0.11, 0) })
	-- the slow drop: still coming down when the window ends, so the reveal's swoop always has somewhere to go
	local drop = tween(camera, plan.winEnd, { CFrame = CFrame.lookAt(Vector3.new(0, 110, 210), look) }, Enum.EasingStyle.Quad)
	-- wait for the big moment, listening to the music
	while not skipped do
		if CinematicTiming.feed(detector, now(), loudness()) then
			break
		end
		task.wait()
	end
	local revealT = now()
	-- the reveal: the camera swoops onto the plaza, the title lands with a punch
	drop:Cancel()
	if not skipped then
		tween(camera, C.SwoopSeconds, { CFrame = CFrame.lookAt(Vector3.new(0, 34, 92), look) }, Enum.EasingStyle.Quint)
		local pop = UI.new("UIScale", { Parent = title, Scale = 1.35 })
		TweenService:Create(pop, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		tween(title, 0.4, { TextTransparency = 0 })
	end
	untilT(revealT + plan.subAfter)
	if not skipped then
		tween(sub, 1, { TextTransparency = 0 })
	end
	untilT(plan.storyAt - 1)
	tween(title, 1, { TextTransparency = 1 })
	tween(sub, 1, { TextTransparency = 1 })
	untilT(plan.storyAt)
	-- "Your story starts here..." typed out, then held until the fade
	local line = "Your story starts here..."
	local per = math.min(0.06, (C.StorySeconds * 0.4) / #line)
	for i = 1, #line do
		if skipped then
			break
		end
		story.Text = string.sub(line, 1, i)
		task.wait(per)
	end
	untilT(plan.fadeAt)
	-- the end: the words and the music fade out together and finish with the track
	local fadeLeft = math.max(0.5, plan.length - now())
	tween(story, fadeLeft, { TextTransparency = 1 })
	Audio.cinematic(false, if skipped then 0.8 else fadeLeft)
	untilT(plan.length)

	-- 2. the tutorial: one card per step, Next / Skip tutorial
	if not skipped then
		skip.Text = "Skip tutorial"
		skip.Size = UDim2.fromOffset(150, 40)
		local card = UI.new("Frame", {
			Parent = root,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 0.89, -12),
			Size = UDim2.new(0, 640, 0, 150),
			BackgroundColor3 = UI.C.Night,
			BackgroundTransparency = 0.08,
		}, { UI.corner(14), UI.stroke(UI.C.Gold, 2), UI.pad(16) })
		local head = UI.text({ Parent = card, Text = "", Font = UI.F.Title, TextSize = 24, TextColor3 = UI.C.Gold, Size = UDim2.new(1, 0, 0, 28) })
		local body = UI.text({ Parent = card, Text = "", TextSize = 17, TextColor3 = UI.C.White, Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, -120, 0, 80), TextYAlignment = Enum.TextYAlignment.Top })
		local nextPressed = false
		UI.button("Next", UI.C.Gold, function()
			nextPressed = true
		end, { Parent = card, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(100, 38), TextColor3 = UI.C.Night })
		local function step(heading: string, text: string, where: string?)
			if skipped then
				return
			end
			head.Text, body.Text = heading, text
			if where then
				shot(camera, where, 2.2)
			end
			nextPressed = false
			while not nextPressed and not skipped do
				task.wait(0.05)
			end
		end
		step("Your school", "This plot is yours. Build your academy piece by piece from the Build menu. Your first build is free, but every build takes time to finish.", "plot")
		step("Answer to build faster", "While something is building, open Build and answer revision questions from your own subjects. Every right answer cuts the build timer, up to half of it.", "plot")
		for i, g in Catalog.List do
			step(string.format("Mini-game %d of %d: %s", i, #Catalog.List, g.label), g.blurb .. " Each game starts with a question round: right answers win you better gear.", g.id)
		end
		step("The 1v1 pad", "Step on the 1v1 pad in the plaza, choose your subjects or even chapters, and duel someone who picked the same.", "pad")
		step("Ready?", "That's everything. Your story starts here: good luck!", nil)
		tween(card, 0.4, { BackgroundTransparency = 1 })
	end

	-- back to the game
	tween(top, 0.8, { Size = UDim2.new(1, 0, 0, 0) })
	tween(bottom, 0.8, { Size = UDim2.new(1, 0, 0, 0) })
	task.wait(0.8)
	root:Destroy()
	Audio.cinematic(false)
	camera.CameraType = if oldType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else oldType
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		camera.CameraSubject = hum
	end
	controls(true)
	if mainGui then
		mainGui.Enabled = true
	end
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
