--!strict
-- Pets: buy with coins, choose which one follows you, and see your boost. The server decides everything.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Pets = require(ReplicatedStorage.Shared.PetCatalog)
local UI = require(script.Parent.Kit)
local Confirm = require(script.Parent.Confirm)
local ClientState = require(script.Parent.Parent.ClientState)
local Sprint = require(script.Parent.Parent.Sprint)

local PetsPanel = {}

local panel: Frame
local boostLabel: TextLabel
local rideButton: TextButton
local rows: { [string]: { status: TextLabel, button: TextButton } } = {}
local state: { [string]: any } = {}
local busy = false

local function mult(n: any): string
	return string.format("%.2fx", if type(n) == "number" then n else 1)
end

local function redraw()
	if not panel then
		return
	end
	local boost = state.boost or {}
	local pets = state.pets or {}
	local owned = pets.owned or {}
	local coins = (state.account or {}).coins or 0
	boostLabel.Text = string.format(
		"Your boost: %s XP, %s coins (school stages %d/7%s). Max %s XP. Mini-game prizes are never boosted.",
		mult(boost.xp), mult(boost.coins), boost.stages or 0,
		if boost.pet and Pets.ById[boost.pet] then ", " .. Pets.ById[boost.pet].name else "",
		mult(Config.Boosts.MaxXp)
	)
	rideButton.Visible = pets.equipped ~= nil and Config.Ride.Enabled
	rideButton.Text = if pets.riding then "Get off (R)" else "Ride your pet (R)"
	for id, row in rows do
		local pet = Pets.ById[id]
		if owned[id] then
			local out = pets.equipped == id
			row.status.Text = if boost.pet == id then "Owned. Counts for your boost." else "Owned."
			row.button.Text = if out then "Put away" else "Take out"
			row.button.BackgroundColor3 = UI.C.Royal
		else
			row.status.Text = string.format("%s coins%s", Format.number(pet.cost), if coins < pet.cost then " (not enough yet)" else "")
			row.button.Text = "Buy"
			row.button.BackgroundColor3 = if coins >= pet.cost then UI.C.Gold else UI.C.Deep
		end
	end
end

function PetsPanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	local body
	panel, body = UI.panel(gui, "Pets", UDim2.fromOffset(520, 170 + #Pets.List * 58), close)
	boostLabel = UI.text({ Parent = body, Text = "", TextColor3 = UI.C.Glow, Size = UDim2.new(1, 0, 0, 44) })
	rideButton = UI.button("Ride your pet (R)", UI.C.Sky, function()
		close()
		Sprint.ride()
	end, {
		Parent = body,
		Position = UDim2.fromOffset(0, 52 + #Pets.List * 56),
		Size = UDim2.new(1, 0, 0, 40),
	})
	for i, pet in Pets.List do
		local row = UI.new("Frame", {
			Parent = body,
			BackgroundColor3 = UI.C.Deep,
			Position = UDim2.fromOffset(0, 50 + (i - 1) * 56),
			Size = UDim2.new(1, 0, 0, 50),
		}, { UI.corner(8), UI.pad(6) })
		UI.text({ Parent = row, Text = string.format("%s  +%d%% XP", pet.name, math.floor(pet.xpBonus * 100 + 0.5)), Font = UI.F.Bold, Size = UDim2.new(1, -110, 0, 20) })
		local status = UI.text({ Parent = row, Text = pet.blurb, TextSize = 14, TextColor3 = UI.C.Ice, Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, -110, 0, 18) })
		local button = UI.button("Buy", UI.C.Gold, function()
			if busy then
				return
			end
			local owned = ((state.pets or {}).owned or {})[pet.id]
			if owned then
				busy = true
				local out = (state.pets or {}).equipped == pet.id
				local r = ClientState.invoke("EquipPet", if out then nil else pet.id)
				busy = false
				toast(r.message or "", if r.ok then "good" else "warn")
				return
			end
			Confirm.ask(pet.name, Format.number(pet.cost) .. " coins", function()
				busy = true
				local r = ClientState.invoke("BuyPet", pet.id)
				busy = false
				toast(r.message or "", if r.ok then "good" else "warn")
			end)
		end, { Parent = row, Position = UDim2.new(1, -100, 0, 2), Size = UDim2.fromOffset(100, 34) })
		rows[pet.id] = { status = status, button = button }
	end
end

function PetsPanel.open()
	redraw()
	UI.pop(panel)
end

function PetsPanel.close()
	UI.hide(panel)
end

function PetsPanel.update(s: { [string]: any })
	state = s
	redraw()
end

return PetsPanel
