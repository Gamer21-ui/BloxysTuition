--!strict
-- The study apartment (Shared/HomeCatalog, HomeRules): every player with a school plot also has a flat of their own
-- just outside its gate, with a free study desk from the first visit (the comeback rule: nobody is locked out of
-- studying). The Home menu sells furniture for coins, charged through the website (Api.spend, item "home:<id>",
-- request id "home-<userId>-<id>", so each item is charged once ever: buying again after a crash is free).
-- What a player owns is kept in the DataStore "Home_v1". Sitting at the desk or the PC opens the study screen
-- (StudyService). Built on the server from Builders/Home, one builder per item; taken away when the player leaves.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Catalog = require(ReplicatedStorage.Shared.HomeCatalog)
local HomeRules = require(ReplicatedStorage.Shared.HomeRules)
local TycoonRules = require(ReplicatedStorage.Shared.TycoonRules)
local Api = require(script.Parent.Api)
local Profiles = require(script.Parent.Profiles)
local Remotes = require(script.Parent.Remotes)
local State = require(script.Parent.State)
local Store = require(script.Parent.Store)
local SeatService = require(script.Parent.SeatService)
local StudyService = require(script.Parent.StudyService)
local Plots = require(ServerScriptService.Server.World.Plots)

local BuildersFolder = ServerScriptService.Server.Builders.Home

local STORE = "Home_v1"

local HomeService = {}

type Session = { owned: HomeRules.Owned, loaded: boolean, dirty: boolean }
local sessions: { [Player]: Session } = {}

local function key(player: Player): string
	return "u_" .. player.UserId
end

local function pricing(player: Player): HomeRules.Pricing
	local b = Profiles.get(player).balance
	return TycoonRules.pricing(b.tier, b.track)
end

-- the flat's floor centre for this plot (y = the top of the floor)
function HomeService.origin(plot: Plots.Plot): CFrame
	local L = Catalog.Lot
	return plot.origin * CFrame.new(L.x, Catalog.FloorTop, L.z)
end

local function place(player: Player, plot: Plots.Plot, item: Catalog.Item)
	if plot.home:FindFirstChild(item.id) then
		return
	end
	local mod = BuildersFolder:FindFirstChild(item.builder)
	if not (mod and mod:IsA("ModuleScript")) then
		warn("[Home] no builder for " .. item.id)
		return
	end
	local ok, model = pcall(function()
		local at = item.at
		local cf = HomeService.origin(plot) * CFrame.new(at.x, 0, at.z) * CFrame.Angles(0, math.rad(at.rot), 0)
		return (require(mod) :: any)(cf) :: Model
	end)
	if not ok or not model then
		warn("[Home] couldn't build " .. item.id .. ": " .. tostring(model))
		return
	end
	model.Name = item.id
	model.Parent = plot.home
	if item.id == "flat" then
		local sign = model:FindFirstChild("NameSign", true)
		local label = sign and sign:FindFirstChildWhichIsA("TextLabel", true)
		if label then
			label.Text = player.DisplayName .. "'s Flat"
		end
	end
	SeatService.attach(model)
	if item.study then
		StudyService.attach(model)
	end
end

local function render(player: Player)
	local sess = sessions[player]
	local plot = Plots.of(player)
	if not sess or not plot then
		return
	end
	for _, item in Catalog.List do
		if HomeRules.owns(sess.owned, item.id) then
			place(player, plot, item)
		end
	end
end

-- only after a purchase; merged with what is saved, so an item bought on another server is never lost
local function save(player: Player)
	local sess = sessions[player]
	if not sess or not sess.loaded or not sess.dirty then
		return
	end
	sess.dirty = false
	local mine = sess.owned
	local ok = Store.update(STORE, key(player), function(old)
		local merged = HomeRules.sanitize(old)
		for id, t in mine do
			merged[id] = merged[id] or t
		end
		return { v = 1, owned = merged }
	end)
	if not ok then
		sess.dirty = true -- try again when they leave or the server closes
	end
end

local function buy(player: Player, itemId: any): (boolean, string)
	local sess = sessions[player]
	if not sess or not sess.loaded then
		return false, "Your flat is still loading."
	end
	Profiles.refresh(player, 2)
	local b = Profiles.get(player).balance
	local price = pricing(player)
	local ok, why = HomeRules.canBuy(sess.owned, itemId, b.linked, b.coins, price)
	if not ok then
		return false, why or "You can't buy that."
	end
	local item = Catalog.ById[itemId :: string]
	local r, balance = Api.spend(player.UserId, "coins", HomeRules.cost(item.id, price), "home:" .. item.id, HomeRules.requestId(player.UserId, item.id))
	if not r.ok then
		return false, r.error or "That didn't go through. Try again."
	end
	if balance then
		Profiles.setBalance(player, balance)
	end
	sess.owned[item.id] = os.time()
	sess.dirty = true
	task.spawn(save, player)
	local plot = Plots.of(player)
	if plot then
		place(player, plot, item)
	end
	Remotes.fire(player, "Sfx", "Buy")
	State.push(player)
	return true, item.name .. " is in your flat now."
end

local function onJoin(player: Player)
	local sess: Session = { owned = {}, loaded = false, dirty = false }
	sessions[player] = sess
	local ok, raw = Store.get(STORE, key(player))
	if sessions[player] ~= sess then
		return
	end
	if not ok then
		Remotes.toast(player, "Couldn't load your flat's furniture. Rejoin to try again.", "bad")
	end
	sess.owned = if ok then HomeRules.sanitize(raw) else {}
	sess.loaded = ok
	-- the plot is claimed by TycoonService when the player joins: wait for it a moment
	local waited = 0
	while not Plots.of(player) and waited < 15 and player.Parent do
		task.wait(0.5)
		waited += 0.5
	end
	render(player)
	State.push(player)
end

local function onLeave(player: Player)
	save(player)
	sessions[player] = nil -- the flat itself goes with the plot (Plots.release)
end

function HomeService.start()
	State.provide("home", function(player)
		local sess = sessions[player]
		if not sess then
			return nil
		end
		local owned = {}
		for _, item in Catalog.List do
			if HomeRules.owns(sess.owned, item.id) then
				owned[item.id] = true
			end
		end
		return { loaded = sess.loaded, hasPlot = Plots.of(player) ~= nil, owned = owned, prices = HomeRules.prices(pricing(player)) }
	end)

	Remotes.handle("HomeBuy", 10, function(player, itemId: any)
		local result: { [string]: any } = { ok = false, message = "Please wait..." }
		Profiles.withLock(player, "build", function() -- the same lock as tycoon builds and pets: one coin spend at a time
			local ok, message = buy(player, itemId)
			result = { ok = ok, message = message }
		end)
		return result
	end)

	Remotes.handle("GoHome", 10, function(player)
		local plot = Plots.of(player)
		local character = player.Character
		if not plot then
			return { ok = false, message = "Your flat comes with a school plot, and this server's plots are all taken." }
		end
		if not character then
			return { ok = false, message = "Try again in a moment." }
		end
		SeatService.standUp(player)
		-- just inside the door, looking into the room
		local inside = HomeService.origin(plot) * CFrame.new(Catalog.Inside.w / 2 - 3, 3, 0)
		character:PivotTo(CFrame.lookAt(inside.Position, (HomeService.origin(plot) * CFrame.new(0, 3, 0)).Position))
		return { ok = true }
	end)

	Players.PlayerAdded:Connect(onJoin)
	Players.PlayerRemoving:Connect(onLeave)
	for _, p in Players:GetPlayers() do
		task.spawn(onJoin, p)
	end
	game:BindToClose(function()
		for p in sessions do
			save(p)
		end
	end)
end

return HomeService
