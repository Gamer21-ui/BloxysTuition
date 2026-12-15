--!strict
-- Tokens -> coins. The website sets the rate and the weekly limit; this only shows and asks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Format = require(ReplicatedStorage.Shared.Format)
local UI = require(script.Parent.Kit)
local ClientState = require(script.Parent.Parent.ClientState)

local ConvertPanel = {}

local panel: Frame
local info: TextLabel
local amountLabel: TextLabel
local resultLabel: TextLabel
local amount = 0
local account: { [string]: any } = {}

local function limits(): (number, number, number)
	local step = account.convertStep or 2
	local rate = account.convertRate or 2.5
	local most = account.tokens or 0
	if type(account.convertMax) == "number" then
		most = math.min(most, account.convertMax)
	end
	most -= most % step
	return step, rate, math.max(0, most)
end

local function redraw()
	if not panel then
		return
	end
	local step, rate, most = limits()
	amount = math.clamp(amount, 0, most)
	amount -= amount % step
	info.Text = string.format(
		"You have %s tokens and %s coins.\n%d tokens = %s coins. You can convert up to %d tokens right now.",
		Format.number(account.tokens or 0), Format.number(account.coins or 0), step, tostring(step * rate), most
	)
	amountLabel.Text = tostring(amount) .. " tokens"
	resultLabel.Text = "= " .. Format.number(math.floor(amount * rate)) .. " coins"
end

function ConvertPanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	local body
	panel, body = UI.panel(gui, "Convert tokens to coins", UDim2.fromOffset(440, 300), close)
	info = UI.text({ Parent = body, Text = "", Size = UDim2.new(1, 0, 0, 60) })
	local row = UI.new("Frame", { Parent = body, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 0, 44) })
	UI.button("-", UI.C.Deep, function()
		local step = limits()
		amount -= step
		redraw()
	end, { Parent = row, Size = UDim2.fromOffset(44, 44) })
	amountLabel = UI.text({ Parent = row, Text = "", Font = UI.F.Title, TextSize = 22, TextColor3 = UI.C.Token, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(50, 0), Size = UDim2.new(1, -100, 1, 0) })
	UI.button("+", UI.C.Deep, function()
		local step = limits()
		amount += step
		redraw()
	end, { Parent = row, Position = UDim2.new(1, -44, 0, 0), Size = UDim2.fromOffset(44, 44) })
	resultLabel = UI.text({ Parent = body, Text = "", Font = UI.F.Bold, TextColor3 = UI.C.Gold, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 120), Size = UDim2.new(1, 0, 0, 24) })
	local busy = false
	UI.button("Convert", UI.C.Token, function()
		if busy or amount <= 0 then
			return
		end
		busy = true
		local r = ClientState.invoke("Convert", amount)
		busy = false
		toast(r.message or "", if r.ok then "good" else "warn")
		if r.ok then
			amount = 0
			redraw()
		end
	end, { Parent = body, Position = UDim2.fromOffset(0, 156), Size = UDim2.new(1, 0, 0, 42) })
end

function ConvertPanel.open()
	if not account.linked then
		amount = 0
	end
	redraw()
	UI.pop(panel)
end

function ConvertPanel.close()
	panel.Visible = false
end

function ConvertPanel.update(state: { [string]: any })
	account = state.account or {}
	redraw()
end

return ConvertPanel
