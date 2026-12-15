--!strict
-- Short messages that slide in at the bottom of the screen, as small notebook cards in the current theme:
-- theme background, border and text, with a coloured strip on the left for the kind (good, warn, bad, info).
-- They live in the main ScreenGui, so UI.applyTheme re-colours the ones on screen when the theme changes.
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

-- read at show time, so a theme change is picked up (info uses the theme's accent)
local function kindColor(kind: string?): Color3
	if kind == "good" then
		return UI.C.Good
	elseif kind == "bad" then
		return UI.C.Danger
	elseif kind == "warn" then
		return UI.C.Gold
	end
	return UI.C.Sky
end

local order = 0

function Toasts.show(text: string, kind: string?)
	if not holder or text == nil or text == "" then
		return
	end
	order += 1
	local card = UI.new("CanvasGroup", {
		Parent = holder,
		LayoutOrder = order,
		BackgroundColor3 = UI.C.Navy,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		GroupTransparency = 1,
	}, { UI.corner(8), UI.stroke(UI.C.Royal, 1.5) })
	local strip = UI.new("Frame", { Parent = card, BackgroundColor3 = kindColor(kind), BorderSizePixel = 0, Size = UDim2.new(0, 6, 1, 0) })
	strip:SetAttribute("NoTheme", true) -- the kind's colour, not a theme colour
	UI.new("TextLabel", {
		Parent = card,
		Text = text,
		Font = UI.F.Bold,
		TextSize = 16,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = UI.C.White,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -26, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, { UI.new("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }) })
	local scale = UI.new("UIScale", { Parent = card, Scale = 0.92 })
	TweenService:Create(card, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { GroupTransparency = 0 }):Play()
	TweenService:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(4, function()
		TweenService:Create(card, TweenInfo.new(0.35), { GroupTransparency = 1 }):Play()
		task.wait(0.35)
		card:Destroy()
	end)
end

return Toasts
