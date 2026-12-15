--!strict
-- Everything the player hears (all sound IDs are in Config.Sounds; SoundKit plays them):
--   * music: Hub near the centre, Tycoon out at the plots, MiniGame during a match; cross-faded
--   * footsteps for every character nearby: Roblox's own (faster when sprinting) on the Effects volume, or a step
--     sound of your own (Config.Sounds.Effects.Step); riding a pet plays the pet's steps instead
--   * pets now and then make their sound
--   * coins and tokens going up, buying something (the server says "Buy"), winning or losing a mini-game
--   * button clicks and menus opening, in the set of the GUI theme in use (Config.Sounds.Clicks)
--   * the Music and Effects volumes from the Theme menu, set on this player's copy of the two SoundGroups
-- Hits are played by the server at the character that was hit (SoundKit.hit), so everyone nearby hears them.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local SoundKit = require(ReplicatedStorage.Shared.SoundKit)
local Theme = require(ReplicatedStorage.Shared.Theme)
local ClientState = require(script.Parent.ClientState)
local UI = require(script.Parent.UI.Kit)

local Audio = {}

local S = Config.Sounds
local player = Players.LocalPlayer
local clickSet = "midnight"
local lastMoney: { coins: number?, tokens: number? }? = nil

-- ---------------------------------------------------------------- volumes and theme clicks

function Audio.update(state: { [string]: any })
	local settings = state.settings or {}
	if type(settings.music) == "number" then
		SoundKit.group("Music").Volume = settings.music
	end
	if type(settings.effects) == "number" then
		SoundKit.group("Effects").Volume = settings.effects
	end
	local account = state.account or {}
	clickSet = SoundKit.clickSet(settings.theme, Theme.siteKey(account.siteTheme))
	-- coins / tokens going up
	if account.loaded and account.linked then
		local now = { coins = tonumber(account.coins), tokens = tonumber(account.tokens) }
		for _, name in SoundKit.moneySounds(lastMoney, now) do
			SoundKit.play(S.Effects[name])
		end
		lastMoney = now
	end
end

local function clicks(): { click: SoundKit.Entry, open: SoundKit.Entry }
	return S.Clicks[clickSet] or S.Clicks.midnight
end

-- ---------------------------------------------------------------- music

local music: { [string]: Sound } = {}
local current = ""

local function fadeTo(zone: string)
	if zone == current then
		return
	end
	current = zone
	local fade = TweenInfo.new(S.FadeSeconds, Enum.EasingStyle.Sine)
	for name, sound in music do
		local entry = S.Music[name]
		if name == zone then
			if not sound.IsPlaying then
				sound.Volume = 0
				sound:Play()
			end
			TweenService:Create(sound, fade, { Volume = entry.volume }):Play()
		elseif sound.IsPlaying then
			local t = TweenService:Create(sound, fade, { Volume = 0 })
			t.Completed:Once(function()
				if current ~= name then
					sound:Pause() -- picks up where it was next time
				end
			end)
			t:Play()
		end
	end
end

local function startMusic()
	for name, entry in S.Music do
		local s = SoundKit.make(entry, SoundService :: Instance, "Music")
		if s then
			s.Name = "Music" .. name
			s.Looped = true
			s.Volume = 0
			music[name] = s
		end
	end
	task.spawn(function()
		while true do
			local character = player.Character
			local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
			if root then
				fadeTo(SoundKit.zone(root.Position.X, root.Position.Z, player:GetAttribute("InMatch") == true))
			end
			task.wait(0.5)
		end
	end)
end

-- ---------------------------------------------------------------- footsteps

type Walker = { walked: number, running: Sound?, baseVolume: number }
local walkers: { [Model]: Walker } = {}
local rng = Random.new()

local function customSteps(): boolean
	return SoundKit.audible(S.Effects.Step)
end

-- Roblox's own character sounds go on the Effects volume; its running sound is silent while riding, or when the
-- game plays steps of its own
local function setup(character: Model): Walker
	local existing = walkers[character]
	if existing then
		return existing
	end
	local w: Walker = { walked = 0, running = nil, baseVolume = 0.5 }
	walkers[character] = w
	local root = character:WaitForChild("HumanoidRootPart", 5)
	if root then
		local function adopt(d: Instance)
			if d:IsA("Sound") then
				d.SoundGroup = SoundKit.group("Effects")
				if d.Name == "Running" then
					w.running = d
					w.baseVolume = d.Volume
				end
			end
		end
		for _, d in root:GetChildren() do
			adopt(d)
		end
		root.ChildAdded:Connect(adopt)
	end
	character.Destroying:Connect(function()
		walkers[character] = nil
	end)
	return w
end

local function stepFor(owner: Player?, speed: number): (SoundKit.Entry?, number)
	if owner and owner:GetAttribute("Riding") ~= nil then
		return S.Effects.PetStep, S.PetStride
	end
	if not customSteps() then
		return nil, 0
	end
	if speed > Config.Sprint.WalkSpeed * 1.3 then
		if SoundKit.audible(S.Effects.SprintStep) then
			return S.Effects.SprintStep, S.StepStride * 1.3
		end
		return { id = S.Effects.Step.id, volume = S.Effects.Step.volume, speed = (S.Effects.Step.speed or 1) * 1.15 }, S.StepStride * 1.3
	end
	return S.Effects.Step, S.StepStride
end

local function footsteps(dt: number)
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	for _, p in Players:GetPlayers() do
		local c = p.Character
		local root = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if c and root and hum and (root.Position - eye).Magnitude < 120 then
			local w = setup(c)
			local v = root.AssemblyLinearVelocity
			local speed = Vector3.new(v.X, 0, v.Z).Magnitude
			local entry, stride = stepFor(p, speed)
			local riding = p:GetAttribute("Riding") ~= nil
			if w.running then
				w.running.Volume = if riding or customSteps() then 0 else w.baseVolume
			end
			local moving = hum.MoveDirection.Magnitude > 0.1 and hum.FloorMaterial ~= Enum.Material.Air and speed > 2
			if entry and moving and stride > 0 then
				w.walked += speed * dt
				if w.walked >= stride then
					w.walked = 0
					SoundKit.play(entry, root, rng:NextNumber(0.93, 1.07), rng:NextNumber(0.85, 1))
				end
			else
				w.walked = 0
			end
		end
	end
end

-- ---------------------------------------------------------------- pets

local nextPetSound: { [Model]: number } = {}

local function petSounds()
	local folder = workspace:FindFirstChild("Pets")
	local camera = workspace.CurrentCamera
	if not folder or not camera then
		return
	end
	local now = os.clock()
	for _, m in folder:GetChildren() do
		local id = m:GetAttribute("PetId")
		local part = if m:IsA("Model") then m.PrimaryPart else nil
		if m:IsA("Model") and type(id) == "string" and part then
			local at = nextPetSound[m]
			if not at then
				nextPetSound[m] = now + rng:NextNumber(S.PetEvery[1], S.PetEvery[2])
				m.Destroying:Connect(function()
					nextPetSound[m] = nil
				end)
			elseif now >= at then
				nextPetSound[m] = now + rng:NextNumber(S.PetEvery[1], S.PetEvery[2])
				if (part.Position - camera.CFrame.Position).Magnitude <= S.PetHear then
					SoundKit.play(S.Pets[id], part, rng:NextNumber(0.95, 1.05))
				end
			end
		end
	end
end

-- ---------------------------------------------------------------- start

function Audio.start()
	SoundKit.group("Music")
	SoundKit.group("Effects")
	UI.sounds.click = function()
		SoundKit.play(clicks().click)
	end
	UI.sounds.open = function()
		SoundKit.play(clicks().open)
	end
	UI.sounds.close = function()
		SoundKit.play(clicks().open, nil, 0.8, 0.7) -- the opening sound, lower and softer
	end
	ClientState.event("Sfx").OnClientEvent:Connect(function(name: string)
		SoundKit.play(S.Effects[name])
	end)
	ClientState.event("Match").OnClientEvent:Connect(function(kind: string, data: any)
		if kind == "end" and type(data) == "table" and (tonumber(data.players) or 0) > 1 then
			SoundKit.play(if data.place == 1 then S.Effects.Victory else S.Effects.Defeat)
		end
	end)
	startMusic()
	RunService.Heartbeat:Connect(footsteps)
	task.spawn(function()
		while true do
			task.wait(1)
			petSounds()
		end
	end)
end

return Audio
