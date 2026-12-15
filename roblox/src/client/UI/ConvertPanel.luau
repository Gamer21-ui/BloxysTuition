--!strict
-- Tokens -> coins. The website sets the rate and the weekly limit; this only shows and asks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Format = require(ReplicatedStorage.Shared.Format)
local UI = require(script.Parent.Kit)
local Confirm = require(script.Parent.Confirm)
local ClientState = require(script.Parent.Parent.ClientState)

local ConvertPanel = {}

local panel: Frame
local info: TextLabel
local amountBox: TextBox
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
		"You have %s tokens and %s coins.\n%d tokens = %s coins. Type or pick an amount: up to %d tokens right now.",
		Format.number(account.tokens or 0), Format.number(account.coins or 0), step, tostring(step * rate), most
	)
	if not amountBox:IsFocused() then
		amountBox.Text = tostring(amount)
	end
	resultLabel.Text = "= " .. Format.number(math.floor(amount * rate)) .. " coins"
end

function ConvertPanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	local body
	panel, body = UI.panel(gui, "Convert tokens to coins", UDim2.fromOffset(440, 300), close)
	info = UI.text({ Parent = body, Text = "", Size = UDim2.new(1, 0, 0, 60) })
	local row = UI.new("Frame", { Parent = body, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 0, 44) })
	local minus = UI.button("-", UI.C.Deep, function()
		local step = limits()
		amount -= step
		redraw()
	end, { Parent = row, Size = UDim2.fromOffset(44, 44) })
	minus:SetAttribute("Grow", "left") -- the pair grows outward, mirroring each other
	-- type an amount: kept to steps of `step`, between 0 and the most allowed now (tokens owned, weekly cap)
	amountBox = UI.new("TextBox", {
		Parent = row,
		Text = "0",
		PlaceholderText = "tokens",
		ClearTextOnFocus = true,
		Font = UI.F.Title,
		TextSize = 22,
		TextColor3 = UI.C.Token,
		BackgroundColor3 = UI.C.Navy,
		Position = UDim2.fromOffset(50, 0),
		Size = UDim2.new(1, -100, 1, 0),
	}, { UI.corner(8), UI.stroke(UI.C.Token, 1) })
	amountBox:GetPropertyChangedSignal("Text"):Connect(function()
		local digits = string.gsub(amountBox.Text, "%D", "")
		if digits ~= amountBox.Text then
			amountBox.Text = digits -- numbers only
		end
	end)
	amountBox.FocusLost:Connect(function()
		amount = tonumber(amountBox.Text) or 0
		redraw() -- clamps to 0..most and rounds down to a step
		amountBox.Text = tostring(amount)
	end)
	local plus = UI.button("+", UI.C.Deep, function()
		local step = limits()
		amount += step
		redraw()
	end, { Parent = row, Position = UDim2.new(1, -44, 0, 0), Size = UDim2.fromOffset(44, 44) })
	plus:SetAttribute("Grow", "right")
	resultLabel = UI.text({ Parent = body, Text = "", Font = UI.F.Bold, TextColor3 = UI.C.Gold, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 120), Size = UDim2.new(1, 0, 0, 24) })
	local busy = false
	UI.button("Convert", UI.C.Token, function()
		if amountBox:IsFocused() then
			amountBox:ReleaseFocus(true)
		end
		amount = tonumber(amountBox.Text) or amount
		redraw()
		if busy or amount <= 0 then
			return
		end
		local chosen = amount
		local _, rate = limits()
		Confirm.ask(Format.number(math.floor(chosen * rate)) .. " coins", Format.number(chosen) .. " tokens", function()
			busy = true
			local r = ClientState.invoke("Convert", chosen)
			busy = false
			toast(r.message or "", if r.ok then "good" else "warn")
			if r.ok then
				amount = 0
				redraw()
			end
		end)
	end, { Parent = body, Position = UDim2.fromOffset(0, 156), Size = UDim2.new(1, 0, 0, 42) })
end

function ConvertPanel.open()
	if not account.linked then
		amount = 0
	end
	redraw()
	UI.pop(panel)
	task.spawn(ClientState.invoke, "ConvertInfo") -- fresh weekly limits arrive through the state
end

function ConvertPanel.close()
	UI.hide(panel)
end

function ConvertPanel.update(state: { [string]: any })
	account = state.account or {}
	redraw()
end

return ConvertPanel
