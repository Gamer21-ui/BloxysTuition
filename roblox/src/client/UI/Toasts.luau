--!strict
-- Short messages that slide in at the bottom of the screen.
local TweenService = game:GetService("TweenService")
local UI = require(script.Parent.Kit)

local Toasts = {}
local holder: Frame

function Toasts.mount(gui: ScreenGui)
	holder = UI.new("Frame", {
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24),
		Size = UDim2.fromOffset(460, 220),
		BackgroundTransparency = 1,
	}, { UI.new("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
end

local COLORS = { good = UI.C.Good, bad = UI.C.Danger, warn = UI.C.Gold, info = UI.C.Sky }
local order = 0

function Toasts.show(text: string, kind: string?)
	if not holder or text == nil or text == "" then
		return
	end
	order += 1
	local color = COLORS[kind or "info"] or UI.C.Sky
	local t = UI.new("TextLabel", {
		Parent = holder,
		LayoutOrder = order,
		Text = text,
		Font = UI.F.Bold,
		TextSize = 16,
		TextWrapped = true,
		TextColor3 = UI.C.White,
		BackgroundColor3 = UI.C.Night,
		Size = UDim2.new(1, 0, 0, 40),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, { UI.corner(10), UI.stroke(color, 2), UI.pad(10) })
	task.delay(4, function()
		TweenService:Create(t, TweenInfo.new(0.4), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		task.wait(0.4)
		t:Destroy()
	end)
end

return Toasts
