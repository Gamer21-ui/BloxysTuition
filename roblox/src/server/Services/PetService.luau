--!strict
-- Phase 6 pets. Bought once with coins through the website (Api.spend), like tycoon upgrades, with the request id
-- "pet-<userId>-<petId>": the website charges each pet once ever, so buying again after a crash is free.
-- The best pet owned adds its bonus to the XP boost (Boosts / BoostRules); the equipped one follows you around.
-- Owned pets and the equipped one are kept in a DataStore.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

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

type Session = { owned: { [string]: number }, equipped: string?, loaded: boolean, model: Model? }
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
	model.Parent = folder
	sess.model = model
end

local function follow(dt: number)
	local t = os.clock()
	for player, sess in sessions do
		local model = sess.model
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if model and model.PrimaryPart and root then
			local hover = if model:GetAttribute("Hover") then 2.5 else 0
			local base = root.CFrame * CFrame.new(3, -2.6 + hover + math.sin(t * 3) * 0.25, 3)
			local look = root.CFrame.LookVector
			local goal = CFrame.lookAt(base.Position, base.Position + Vector3.new(look.X, 0, look.Z))
			local alpha = math.clamp(dt * 8, 0, 1)
			model:PivotTo(model:GetPivot():Lerp(goal, alpha))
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
		return { loaded = sess.loaded, owned = sess.owned, equipped = sess.equipped }
	end)

	Remotes.handle("BuyPet", 10, function(player, petId: any)
		local result: { [string]: any } = { ok = false, message = "Please wait..." }
		Profiles.withLock(player, "build", function() -- same lock as tycoon builds: one coin spend at a time
			local ok, message = buy(player, petId)
			result = { ok = ok, message = message }
		end)
		return result
	end)

	Remotes.handle("EquipPet", 20, function(player, petId: any)
		local ok, message = equip(player, petId)
		return { ok = ok, message = message }
	end)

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
		task.spawn(onJoin, p)
	end
	RunService.Heartbeat:Connect(follow)
end

return PetService
