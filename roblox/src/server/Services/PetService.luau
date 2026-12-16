--!strict
-- Phase 6 pets. Bought once with coins through the website (Api.spend), like tycoon upgrades, with the request id
-- "pet-<userId>-<petId>": the website charges each pet once ever, so buying again after a crash is free.
-- The best pet owned adds its bonus to the XP boost (Boosts / BoostRules); the equipped one follows you around.
-- Owned pets and the equipped one are kept in a DataStore.
-- Riding (press R): the pet grows to Config.Ride.Height, is welded under its rider (so it moves with them smoothly
-- for everyone) and the rider's hip height goes up to sit on its back; the client sets the speed (Config.moveSpeed).
-- Off in mini-games, when sitting down, dying, or changing pet.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config)
local Pets = require(ReplicatedStorage.Shared.PetCatalog)
local Api = require(script.Parent.Api)
local Boosts = require(script.Parent.Boosts)
local Profiles = require(script.Parent.Profiles)
local Remotes = require(script.Parent.Remotes)
local State = require(script.Parent.State)
local Store = require(script.Parent.Store)

local BuildersFolder = ServerScriptService.Server.Builders.Pets

local STORE = "Pets_v1"

local PetService = {}

type Ride = { hipHeight: number, humanoid: Humanoid, welds: { Instance }, scale: number }
type Session = { owned: { [string]: number }, equipped: string?, loaded: boolean, model: Model?, ride: Ride? }
local sessions: { [Player]: Session } = {}

local folder = Instance.new("Folder")
folder.Name = "Pets"
folder.Parent = workspace

local function key(player: Player): string
	return "u_" .. player.UserId
end

local function sanitize(raw: any): ({ [string]: number }, string?)
	local owned: { [string]: number } = {}
	if type(raw) == "table" and type(raw.owned) == "table" then
		for id, t in raw.owned do
			if Pets.ById[id] and type(t) == "number" then
				owned[id] = t
			end
		end
	end
	local equipped = if type(raw) == "table" and type(raw.equipped) == "string" and owned[raw.equipped] then raw.equipped else nil
	return owned, equipped
end

local function save(player: Player): boolean
	local sess = sessions[player]
	if not sess or not sess.loaded then
		return false
	end
	local owned, equipped = sess.owned, sess.equipped
	return (Store.update(STORE, key(player), function(old)
		local merged = sanitize(old) -- never lose a pet another server saved
		for id, t in owned do
			merged[id] = merged[id] or t
		end
		return { v = 1, owned = merged, equipped = equipped }
	end))
end

-- ---------------------------------------------------------------- the follower model

-- ---------------------------------------------------------------- riding

local function dismount(player: Player, sess: Session)
	local ride = sess.ride
	if not ride then
		return
	end
	sess.ride = nil
	player:SetAttribute("Riding", nil)
	for _, w in ride.welds do
		w:Destroy()
	end
	if ride.humanoid.Parent then
		ride.humanoid.HipHeight = ride.hipHeight
	end
	local model = sess.model
	if model then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.Massless = false
			end
		end
		if ride.scale ~= 1 then
			pcall(function()
				model:ScaleTo(model:GetScale() / ride.scale)
			end)
		end
	end
end

local function mount(player: Player, sess: Session): (boolean, string)
	if not Config.Ride.Enabled then
		return false, "Riding is switched off."
	end
	if player:GetAttribute("InMatch") then
		return false, "No riding in mini-games."
	end
	local model = sess.model
	local character = player.Character
	local h = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not model or not model.PrimaryPart then
		return false, "Take a pet out first (Pets menu)."
	end
	if not h or not root or h.Health <= 0 then
		return false, "Try again in a moment."
	end
	if h.SeatPart then
		return false, "Stand up first (jump)."
	end
	-- grow (or shrink) the pet to a rideable size
	local _, size0 = model:GetBoundingBox()
	local scale = math.clamp(Config.Ride.Height / math.max(size0.Y, 0.5), 0.8, 4)
	if math.abs(scale - 1) > 0.01 then
		local ok = pcall(function()
			model:ScaleTo(model:GetScale() * scale)
		end)
		if not ok then
			scale = 1
		end
	end
	local box, size = model:GetBoundingBox()
	-- how high the rider's middle is above the ground now, and where it goes: on the pet's back
	local legs = if h.RigType == Enum.HumanoidRigType.R6 then 2 else 0
	local ground = h.HipHeight + legs + root.Size.Y / 2
	local seated = size.Y + Config.Ride.SeatLift
	local ride: Ride = { hipHeight = h.HipHeight, humanoid = h, welds = {}, scale = scale }
	h.HipHeight = math.max(0, h.HipHeight + (seated - ground))
	-- put the pet under the rider (feet on the ground once the rider has risen) and weld it there
	local look = root.CFrame.LookVector
	local flat = if Vector3.new(look.X, 0, look.Z).Magnitude > 0.01 then Vector3.new(look.X, 0, look.Z).Unit else Vector3.new(0, 0, -1)
	local base = CFrame.lookAt(root.Position, root.Position + flat) * CFrame.new(0, -seated + size.Y / 2, 0.4)
	local pivotFromBox = box:ToObjectSpace(model:GetPivot())
	model:PivotTo(base * pivotFromBox)
	local primary = model.PrimaryPart :: BasePart
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.Massless = true
			d.CanCollide = false
			if d ~= primary then
				local w = Instance.new("WeldConstraint")
				w.Part0 = primary
				w.Part1 = d
				w.Parent = d
				table.insert(ride.welds, w)
			end
		end
	end
	local w = Instance.new("WeldConstraint")
	w.Name = "RideWeld"
	w.Part0 = root
	w.Part1 = primary
	w.Parent = primary
	table.insert(ride.welds, w)
	sess.ride = ride
	player:SetAttribute("Riding", sess.equipped)
	-- off when sitting down or dying
	local conns: { RBXScriptConnection } = {}
	local function off()
		for _, c in conns do
			c:Disconnect()
		end
		if sess.ride == ride then
			dismount(player, sess)
		end
	end
	table.insert(conns, h:GetPropertyChangedSignal("SeatPart"):Connect(function()
		if h.SeatPart then
			off()
		end
	end))
	table.insert(conns, h.Died:Connect(off))
	table.insert(conns, w.Destroying:Connect(off))
	return true, "Riding! Hold Shift to go even faster. Press R to get off."
end

function PetService.ride(player: Player, on: boolean?): (boolean, string)
	local sess = sessions[player]
	if not sess or not sess.loaded then
		return false, "Your pets are still loading."
	end
	local want = if on == nil then sess.ride == nil else on
	if not want then
		dismount(player, sess)
		return true, "Off your pet."
	end
	if sess.ride then
		return true, "Already riding."
	end
	return mount(player, sess)
end

local function despawn(sess: Session)
	if sess.model then
		sess.model:Destroy()
		sess.model = nil
	end
end

local function spawnPet(player: Player)
	local sess = sessions[player]
	if not sess then
		return
	end
	dismount(player, sess)
	despawn(sess)
	local pet = sess.equipped and Pets.ById[sess.equipped]
	local character = player.Character
	if not pet or not character then
		return
	end
	local builder = BuildersFolder:FindFirstChild(pet.builder)
	if not builder then
		return
	end
	local ok, model = pcall(function()
		return (require(builder :: ModuleScript) :: any)(character:GetPivot()) :: Model
	end)
	if not ok or not model then
		warn("[Pets] builder failed:", pet.builder, model)
		return
	end
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		end
	end
	model.Name = player.Name .. "_" .. pet.id
	model:SetAttribute("PetId", pet.id) -- the client's pet sounds (Config.Sounds.Pets)
	model:SetAttribute("Owner", player.UserId) -- client/PetFollow moves it after its owner
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- always there to follow (a few parts each)
	model.Parent = folder
	sess.model = model
end

-- Following the owner is done by every player's own client (client/PetFollow.luau): smooth on every screen, and
-- nothing sent over the network each frame (moving it here every Heartbeat sent every pet's parts to everyone,
-- 60 times a second). The server only moves the pet now and then, so the server copy stays near its owner (for the
-- ride and for streaming).
local function nudge()
	for player, sess in sessions do
		local model = sess.model
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if model and model.PrimaryPart and root and not sess.ride and (model:GetPivot().Position - root.Position).Magnitude > 40 then
			local look = root.CFrame.LookVector
			local base = root.CFrame * CFrame.new(3, -2.6, 3)
			model:PivotTo(CFrame.lookAt(base.Position, base.Position + Vector3.new(look.X, 0, look.Z)))
		end
	end
end

-- ---------------------------------------------------------------- buying and equipping

local function buy(player: Player, petId: any): (boolean, string)
	local sess = sessions[player]
	if not sess or not sess.loaded then
		return false, "Your pets are still loading."
	end
	local pet = type(petId) == "string" and Pets.ById[petId] or nil
	if not pet then
		return false, "Unknown pet."
	end
	if sess.owned[pet.id] then
		return false, "You already have " .. pet.name .. "."
	end
	Profiles.refresh(player, 2)
	local b = Profiles.get(player).balance
	if not b.linked then
		return false, "Link your account first."
	end
	if b.coins < pet.cost then
		return false, string.format("Needs %d coins.", pet.cost)
	end
	local r, balance = Api.spend(player.UserId, "coins", pet.cost, "pet:" .. pet.id, "pet-" .. player.UserId .. "-" .. pet.id)
	if not r.ok then
		return false, r.error or "The website said no."
	end
	if balance then
		Profiles.setBalance(player, balance)
	end
	sess.owned[pet.id] = os.time()
	sess.equipped = pet.id
	Remotes.fire(player, "Sfx", "Buy")
	task.spawn(save, player)
	Boosts.setPets(player, sess.owned)
	spawnPet(player)
	State.push(player)
	return true, pet.name .. " joined you! Your boost is now updated."
end

local function equip(player: Player, petId: any): (boolean, string)
	local sess = sessions[player]
	if not sess or not sess.loaded then
		return false, "Your pets are still loading."
	end
	if petId ~= nil and (type(petId) ~= "string" or not sess.owned[petId]) then
		return false, "You don't have that pet."
	end
	sess.equipped = petId
	task.spawn(save, player)
	spawnPet(player)
	State.push(player)
	return true, if petId then "Pet out." else "Pet put away. Your boost still counts."
end

-- ---------------------------------------------------------------- players

local function onJoin(player: Player)
	local sess: Session = { owned = {}, equipped = nil, loaded = false }
	sessions[player] = sess
	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		if sessions[player] == sess then
			spawnPet(player)
		end
	end)
	local ok, raw = Store.get(STORE, key(player))
	if sessions[player] ~= sess then
		return
	end
	if not ok then
		Remotes.toast(player, "Couldn't load your pets. Rejoin to try again.", "bad")
		return
	end
	sess.owned, sess.equipped = sanitize(raw)
	sess.loaded = true
	Boosts.setPets(player, sess.owned)
	spawnPet(player)
	State.push(player)
end

function PetService.start()
	State.provide("pets", function(player)
		local sess = sessions[player]
		if not sess then
			return nil
		end
		return { loaded = sess.loaded, owned = sess.owned, equipped = sess.equipped, riding = sess.ride ~= nil }
	end)

	Remotes.handle("BuyPet", 10, function(player, petId: any)
		local result: { [string]: any } = { ok = false, message = "Please wait..." }
		Profiles.withLock(player, "build", function() -- same lock as tycoon builds: one coin spend at a time
			local ok, message = buy(player, petId)
			result = { ok = ok, message = message }
		end)
		return result
	end)

	Remotes.handle("Ride", 20, function(player, on: any)
		local ok, message = PetService.ride(player, if type(on) == "boolean" then on else nil)
		return { ok = ok, message = message }
	end)

	Remotes.handle("EquipPet", 20, function(player, petId: any)
		local ok, message = equip(player, petId)
		return { ok = ok, message = message }
	end)

	local function watch(player: Player)
		-- mini-games: off the pet at once (the match sets InMatch before anyone is moved)
		player:GetAttributeChangedSignal("InMatch"):Connect(function()
			local sess = sessions[player]
			if sess and player:GetAttribute("InMatch") then
				dismount(player, sess)
			end
		end)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerAdded:Connect(onJoin)
	Players.PlayerRemoving:Connect(function(player)
		local sess = sessions[player]
		if sess then
			save(player)
			despawn(sess)
			sessions[player] = nil
		end
	end)
	for _, p in Players:GetPlayers() do
		watch(p)
		task.spawn(onJoin, p)
	end
	task.spawn(function()
		while true do
			task.wait(2)
			nudge()
		end
	end)
end

return PetService
