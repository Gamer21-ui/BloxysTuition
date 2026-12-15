--!strict
-- Always-on HUD: who you are, coins and tokens, and the menu buttons.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Format = require(ReplicatedStorage.Shared.Format)
local UI = require(script.Parent.Kit)

local Hud = {}

export type Actions = { open: (string) -> (), goToPlot: () -> () }

local nameLabel: TextLabel
local coinsLabel: TextLabel
local tokensLabel: TextLabel
local boostLabel: TextLabel
local linkButton: TextButton
local testBadge: TextLabel

local function pill(parent: Instance, color: Color3, order: number): TextLabel
	local f = UI.new("Frame", {
		Parent = parent,
		LayoutOrder = order,
		BackgroundColor3 = UI.C.Navy,
		Size = UDim2.fromOffset(120, 32),
	}, { UI.corner(16), UI.stroke(color, 2) })
	UI.new("Frame", { Parent = f, BackgroundColor3 = color, Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(8, 7) }, { UI.corner(9) })
	return UI.text({ Parent = f, Text = "0", Font = UI.F.Bold, TextSize = 18, TextColor3 = UI.C.White, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -38, 1, 0) })
end

function Hud.mount(gui: ScreenGui, actions: Actions)
	local top = UI.new("Frame", {
		Parent = gui,
		Position = UDim2.fromOffset(16, 16),
		Size = UDim2.fromOffset(280, 108),
		BackgroundColor3 = UI.C.Night,
		BackgroundTransparency = 0.1,
	}, { UI.corner(12), UI.stroke(UI.C.Royal, 2), UI.pad(10) })
	nameLabel = UI.text({ Parent = top, Text = "Loading...", Font = UI.F.Title, TextSize = 18, TextColor3 = UI.C.White, Size = UDim2.new(1, 0, 0, 22) })
	local row = UI.new("Frame", { Parent = top, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 34) }, { UI.list(Enum.FillDirection.Horizontal, 8) })
	coinsLabel = pill(row, UI.C.Gold, 1)
	tokensLabel = pill(row, UI.C.Token, 2)
	boostLabel = UI.text({ Parent = top, Text = "", TextSize = 14, TextColor3 = UI.C.Glow, Position = UDim2.fromOffset(0, 68), Size = UDim2.new(1, 0, 0, 18) })

	testBadge = UI.text({
		Parent = gui,
		Text = "TEST MODE: fake website (Studio only)",
		Font = UI.F.Bold,
		TextSize = 14,
		TextColor3 = UI.C.Night,
		BackgroundColor3 = UI.C.Gold,
		BackgroundTransparency = 0,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(16, 130),
		Size = UDim2.fromOffset(280, 24),
		Visible = false,
	})
	UI.corner(6).Parent = testBadge

	local menu = UI.new("Frame", {
		Parent = gui,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.fromOffset(140, 360),
		BackgroundTransparency = 1,
	}, { UI.list(Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Right) })
	local function item(text: string, color: Color3, order: number, fn: () -> ()): TextButton
		return UI.button(text, color, fn, { Parent = menu, LayoutOrder = order, Size = UDim2.fromOffset(140, 40) })
	end
	linkButton = item("Link account", UI.C.Glow, 0, function()
		actions.open("Link")
	end)
	linkButton.TextColor3 = UI.C.Night
	item("Build", UI.C.Gold, 1, function()
		actions.open("Build")
	end).TextColor3 = UI.C.Night
	item("My School", UI.C.Royal, 2, actions.goToPlot)
	item("Mini-games", UI.C.Sky, 3, function()
		actions.open("Games")
	end)
	item("Convert", UI.C.Token, 4, function()
		actions.open("Convert")
	end)
	item("Pets", UI.C.Steel, 5, function()
		actions.open("Pets")
	end)
	item("Theme", UI.C.Deep, 6, function()
		actions.open("Theme")
	end)
end

function Hud.update(state: { [string]: any })
	local a = state.account
	if not a then
		return
	end
	if not a.loaded then
		nameLabel.Text = "Loading..."
	elseif a.linked then
		nameLabel.Text = a.name or "Linked"
	else
		nameLabel.Text = "Not linked yet"
	end
	coinsLabel.Text = Format.number(a.coins or 0)
	tokensLabel.Text = Format.number(a.tokens or 0)
	linkButton.Visible = not a.linked
	testBadge.Visible = a.mock == true
	local b = state.boost
	boostLabel.Text = if a.linked and b then string.format("Boost: %.2fx XP, %.2fx coins", b.xp or 1, b.coins or 1) else ""
end

return Hud
