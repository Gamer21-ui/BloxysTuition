--!strict
-- Walk-in places: when a building goes up, this puts a prompt on its marker (Kit.place) and sends each use to
-- that place's own handler module (Server/Places/<id>.luau). Anyone on the server can use a place in any school;
-- the handler is told whose school it is.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Places = require(ReplicatedStorage.Shared.Places)
local Remotes = require(script.Parent.Remotes)
local Types = require(script.Parent.Parent.Places.Types)

local HandlerFolder = script.Parent.Parent.Places

local PlaceService = {}

local handlers: { [string]: Types.Handler } = {}
local lastUse: { [Player]: number } = {}

local function handlerFor(id: string): Types.Handler?
	local cached = handlers[id]
	if cached then
		return cached
	end
	local module = HandlerFolder:FindFirstChild(id)
	if not module or not module:IsA("ModuleScript") then
		warn("[Places] no handler module for " .. id)
		return nil
	end
	local ok, h = pcall(require, module)
	if not ok or type(h) ~= "table" or type((h :: any).use) ~= "function" then
		warn("[Places] handler " .. id .. " failed to load: " .. tostring(h))
		return nil
	end
	handlers[id] = h :: Types.Handler
	return h :: Types.Handler
end

local function say(player: Player, text: string)
	Remotes.toast(player, text, "info")
end

-- Puts a prompt on every place marker in a newly built model. owner = whose school it is.
function PlaceService.attach(building: Model, owner: Player?)
	for _, d in building:GetDescendants() do
		local id = d:GetAttribute("Place")
		if not d:IsA("BasePart") or type(id) ~= "string" then
			continue
		end
		local place = Places.ById[id]
		if not place then
			warn("[Places] unknown place marker " .. id)
			continue
		end
		local spot = d :: BasePart
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "PlacePrompt"
		prompt.ActionText = place.action
		prompt.ObjectText = place.name
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.MaxActivationDistance = Places.PromptDistance
		prompt.RequiresLineOfSight = false
		prompt.Parent = spot
		prompt.Triggered:Connect(function(player: Player)
			if player:GetAttribute("InMatch") then
				return
			end
			local now = os.clock()
			if now - (lastUse[player] or 0) < Places.Cooldown then
				return
			end
			lastUse[player] = now
			local h = handlerFor(place.id)
			if not h then
				return
			end
			local liveOwner = if owner and owner.Parent == Players then owner else nil
			local ok, err = pcall(h.use, player, {
				place = place,
				owner = liveOwner,
				isOwner = liveOwner == player,
				spot = spot,
				building = building,
				say = say,
			})
			if not ok then
				warn("[Places] " .. place.id .. " failed: " .. tostring(err))
			end
		end)
	end
end

Players.PlayerRemoving:Connect(function(player)
	lastUse[player] = nil
end)

return PlaceService
