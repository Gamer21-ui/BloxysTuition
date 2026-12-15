--!strict
-- "Are you sure?" box shown before anything is bought. It names the item and its price. Confirm stays locked for
-- 2.5 seconds while a bar fills across it (with a countdown), so a stray double click can't buy.
-- Cancel works at once. Only one box at a time; asking again replaces the old question.
local TweenService = game:GetService("TweenService")
local UI = require(script.Parent.Kit)

local Confirm = {}
Confirm.Delay = 2.5

local panel: Frame
local question: TextLabel
local priceLabel: TextLabel
local okButton: TextButton
local fill: Frame
local pending: (() -> ())? = nil
local ready = false
local ticket = 0

function Confirm.mount(gui: ScreenGui)
	local body
	panel, body = UI.panel(gui, "Are you sure?", UDim2.fromOffset(400, 250), function()
		Confirm.close()
	end)
	panel.ZIndex = 10 -- above the panel it was asked from
	question = UI.text({ Parent = body, Text = "", Font = UI.F.Bold, TextSize = 18, TextWrapped = true, Size = UDim2.new(1, 0, 0, 48) })
	priceLabel = UI.text({ Parent = body, Text = "", Font = UI.F.Title, TextSize = 22, TextColor3 = UI.C.Gold, Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, 30) })
	UI.button("Cancel", UI.C.Deep, function()
		Confirm.close()
	end, { Parent = body, Position = UDim2.new(0, 0, 1, -46), Size = UDim2.new(0.5, -6, 0, 42) }):SetAttribute("Grow", "left")
	okButton = UI.button("Confirm", UI.C.Good, function()
		if not ready or not pending then
			return
		end
		local fn = pending :: () -> ()
		Confirm.close()
		fn()
	end, { Parent = body, Position = UDim2.new(0.5, 6, 1, -46), Size = UDim2.new(0.5, -6, 0, 42), TextColor3 = UI.C.Night })
	okButton:SetAttribute("Grow", "right")
	okButton.ClipsDescendants = true
	-- the bar that fills while Confirm is locked
	fill = UI.new("Frame", { Parent = okButton, BackgroundColor3 = UI.C.White, BackgroundTransparency = 0.55, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), ZIndex = 0 })
	fill:SetAttribute("NoTheme", true)
end

-- what: "Library (stage 2)"; price: "250 coins". onConfirm runs only if Confirm is pressed after the delay.
function Confirm.ask(what: string, price: string, onConfirm: () -> ())
	ticket += 1
	local mine = ticket
	pending = onConfirm
	ready = false
	question.Text = "Buy " .. what .. "?"
	priceLabel.Text = price
	okButton.BackgroundTransparency = 0.45
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundTransparency = 0.55
	TweenService:Create(fill, TweenInfo.new(Confirm.Delay, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1, 1) }):Play()
	UI.pop(panel)
	task.spawn(function()
		local left = Confirm.Delay
		while left > 0 and ticket == mine do
			okButton.Text = string.format("Confirm (%d)", math.ceil(left))
			local step = math.min(0.25, left)
			task.wait(step)
			left -= step
		end
		if ticket ~= mine then
			return
		end
		ready = true
		okButton.Text = "Confirm"
		okButton.BackgroundTransparency = 0
		TweenService:Create(fill, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
	end)
end

function Confirm.open() end

function Confirm.close()
	ticket += 1
	pending = nil
	ready = false
	if panel then
		UI.hide(panel)
	end
end

function Confirm.update(_state: { [string]: any }) end

return Confirm
