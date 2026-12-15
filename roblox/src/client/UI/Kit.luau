--!strict
-- UI building blocks in the dark blue theme.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage.Shared.Theme)

local UI = {}
UI.C = Theme.Color
UI.F = Theme.Font

type Props = { [string]: any }

function UI.new(className: string, props: Props?, children: { any }?): any
	local inst = Instance.new(className)
	for k, v in (props or {}) :: Props do
		if k ~= "Parent" then
			(inst :: any)[k] = v
		end
	end
	for _, c in (children or {}) :: { any } do
		c.Parent = inst
	end
	if props and props.Parent then
		inst.Parent = (props :: Props).Parent
	end
	return inst
end

function UI.corner(radius: number?): UICorner
	return UI.new("UICorner", { CornerRadius = UDim.new(0, radius or 10) })
end

function UI.stroke(color: Color3?, thickness: number?): UIStroke
	return UI.new("UIStroke", { Color = color or UI.C.Royal, Thickness = thickness or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

function UI.pad(px: number): UIPadding
	local u = UDim.new(0, px)
	return UI.new("UIPadding", { PaddingTop = u, PaddingBottom = u, PaddingLeft = u, PaddingRight = u })
end

function UI.list(dir: Enum.FillDirection?, gap: number?, align: Enum.HorizontalAlignment?): UIListLayout
	return UI.new("UIListLayout", {
		FillDirection = dir or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, gap or 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = align or Enum.HorizontalAlignment.Left,
		-- vertical lists start at the top (centred content in a ScrollingFrame can't be scrolled back up);
		-- horizontal rows stay centred
		VerticalAlignment = if dir == Enum.FillDirection.Horizontal then Enum.VerticalAlignment.Center else Enum.VerticalAlignment.Top,
	})
end

function UI.text(props: Props): TextLabel
	local p: Props = {
		BackgroundTransparency = 1,
		TextColor3 = UI.C.Ice,
		Font = UI.F.Body,
		TextSize = 16,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 20),
	}
	for k, v in props do
		p[k] = v
	end
	return UI.new("TextLabel", p)
end

-- Buttons feel physical: they grow a little and shine on hover, and press in when clicked.
-- Which way a button grows: b:SetAttribute("Grow", "center" | "up" | "left" | "right"). Default: from the centre,
-- and full-width buttons grow upward only (no room at the sides). Buttons placed by a list or grid layout use
-- an even scale instead (their position belongs to the layout).
local QUICK = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
function UI.button(text: string, color: Color3?, onClick: (() -> ())?, props: Props?): TextButton
	local p: Props = {
		Text = text,
		BackgroundColor3 = color or UI.C.Sky,
		TextColor3 = UI.C.White,
		Font = UI.F.Bold,
		TextSize = 16,
		AutoButtonColor = false,
		Size = UDim2.new(0, 120, 0, 36),
	}
	for k, v in (props or {}) :: Props do
		p[k] = v
	end
	local b = UI.new("TextButton", p, { UI.corner(7) })
	local scale = UI.new("UIScale", { Parent = b })
	local shine = UI.new("Frame", {
		Name = "Shine",
		Parent = b,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = b.ZIndex + 1,
	}, { UI.corner(7) })
	local stroke = UI.new("UIStroke", { Parent = b, Color = Color3.new(1, 1, 1), Transparency = 0.85, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	local hovering = false
	local base: { size: UDim2, pos: UDim2 }? = nil -- the button's own size and place while it is animated
	local function inLayout(): boolean
		local parent = b.Parent
		return parent ~= nil and (parent:FindFirstChildOfClass("UIListLayout") ~= nil or parent:FindFirstChildOfClass("UIGridLayout") ~= nil)
	end
	-- state: "rest", "hover" or "press"
	local function look(state: string)
		local shineT = if state == "hover" then 0.88 elseif state == "press" then 0.75 else 1
		local strokeT = if state == "hover" then 0.5 elseif state == "press" then 0.3 else 0.85
		TweenService:Create(shine, QUICK, { BackgroundTransparency = shineT }):Play()
		TweenService:Create(stroke, QUICK, { Transparency = strokeT }):Play()
		if inLayout() then
			TweenService:Create(scale, QUICK, { Scale = if state == "hover" then 1.04 elseif state == "press" then 0.95 else 1 }):Play()
			return
		end
		if state == "rest" then
			if base then
				local back = base
				base = nil
				TweenService:Create(b, QUICK, { Size = back.size, Position = back.pos }):Play()
			end
			return
		end
		if not base then
			base = { size = b.Size, pos = b.Position }
		end
		local from = base :: { size: UDim2, pos: UDim2 }
		local full = from.size.X.Scale >= 0.99
		local dir = (b:GetAttribute("Grow") :: string?) or (if full then "up" else "center")
		local gx, gy = if full then 0 else 6, 4
		if state == "press" then
			gx, gy = if full then 0 else -4, -3
			dir = "center"
		end
		local dx = if dir == "left" then -gx elseif dir == "right" then 0 else -gx / 2
		local dy = if dir == "up" then -gy else -gy / 2
		TweenService:Create(b, QUICK, {
			Size = from.size + UDim2.fromOffset(gx, gy),
			Position = from.pos + UDim2.fromOffset(dx, dy),
		}):Play()
	end
	b.MouseEnter:Connect(function()
		hovering = true
		look("hover")
	end)
	b.MouseLeave:Connect(function()
		hovering = false
		look("rest")
	end)
	b.MouseButton1Down:Connect(function()
		look("press")
	end)
	b.MouseButton1Up:Connect(function()
		look(if hovering then "hover" else "rest")
	end)
	b:GetPropertyChangedSignal("Visible"):Connect(function()
		if not b.Visible then
			hovering = false
			look("rest")
		end
	end)
	if onClick then
		b.Activated:Connect(onClick)
	end
	return b
end

-- A centred panel in the "study notebook" look: a binder spine with rings on the left, faint ruled lines, the
-- title underlined with a highlighter stroke, and a round close button. Returns the panel and its body frame.
-- Open with UI.pop(panel), close with UI.hide(panel): they fade and scale it.
-- Panels sit in this area: the screen minus the menu buttons on the right (140 wide + margins).
UI.MenuWidth = 140
local function panelArea(parent: Instance): Instance
	if not parent:IsA("LayerCollector") then
		return parent
	end
	local area = parent:FindFirstChild("PanelArea")
	if not area then
		area = UI.new("Frame", {
			Name = "PanelArea",
			Parent = parent,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(16, 16),
			Size = UDim2.new(1, -(16 + UI.MenuWidth + 32), 1, -32),
		})
	end
	return area :: Instance
end

-- the scale that fits a panel (offset-sized) inside its area; 1 when there's room
local function fitScale(frame: GuiObject): number
	local area = frame.Parent
	if not frame:GetAttribute("Fit") or not area or not area:IsA("GuiObject") then
		return 1
	end
	local w, h = frame.Size.X.Offset, frame.Size.Y.Offset
	if w <= 0 or h <= 0 then
		return 1
	end
	return math.clamp(math.min(area.AbsoluteSize.X / w, area.AbsoluteSize.Y / h), 0.5, 1)
end

function UI.panel(parent: Instance, title: string, size: UDim2, onClose: () -> ()): (Frame, Frame)
	parent = panelArea(parent)
	local panel = UI.new("Frame", {
		Name = title,
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = size,
		BackgroundTransparency = 1,
		Visible = false,
	}, { UI.new("UISizeConstraint", { MaxSize = Vector2.new(size.X.Offset > 0 and size.X.Offset or 900, 640) }), UI.new("UIScale", {}) })
	local card = UI.new("CanvasGroup", {
		Name = "Card",
		Parent = panel,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = UI.C.Night,
		GroupTransparency = 0,
	}, { UI.corner(10), UI.stroke(UI.C.Royal, 1.5) })
	-- ruled lines
	local lines = UI.new("Frame", { Name = "Ruled", Parent = card, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
	for i = 1, 24 do
		UI.new("Frame", {
			Parent = lines,
			BackgroundColor3 = UI.C.Steel,
			BackgroundTransparency = 0.88,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(18, 48 + i * 26),
			Size = UDim2.new(1, -18, 0, 1),
		})
	end
	-- binder spine and rings
	local spine = UI.new("Frame", { Name = "Spine", Parent = card, BackgroundColor3 = UI.C.Royal, BorderSizePixel = 0, Size = UDim2.new(0, 10, 1, 0) })
	local grad = UI.new("UIGradient", { Parent = spine, Rotation = 90 })
	grad:SetAttribute("ThemeFrom", "Royal")
	grad:SetAttribute("ThemeTo", "Glow")
	grad.Color = ColorSequence.new(UI.C.Royal, UI.C.Glow)
	for i = 1, 3 do
		UI.new("Frame", {
			Parent = card,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = UI.C.Night,
			Position = UDim2.new(0, 5, i / 4, 0),
			Size = UDim2.fromOffset(6, 6),
			ZIndex = 2,
		}, { UI.corner(3) })
	end
	UI.text({
		Parent = card,
		Text = string.upper(title),
		Font = UI.F.Title,
		TextSize = 20,
		TextColor3 = UI.C.White,
		Position = UDim2.fromOffset(28, 12),
		Size = UDim2.new(1, -80, 0, 28),
		ZIndex = 2,
	})
	-- highlighter stroke under the title
	UI.new("Frame", { Parent = card, BackgroundColor3 = UI.C.Glow, BackgroundTransparency = 0.25, Position = UDim2.fromOffset(28, 40), Size = UDim2.fromOffset(64, 4) }, { UI.corner(2) })
	local closeButton = UI.button("X", UI.C.Danger, onClose, { Parent = card, Name = "Close", Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -42, 0, 12), ZIndex = 5 })
	closeButton.TextSize = 16
	local corner = closeButton:FindFirstChildOfClass("UICorner")
	if corner then
		corner.CornerRadius = UDim.new(1, 0)
	end
	local body = UI.new("Frame", {
		Name = "Body",
		Parent = card,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(28, 54),
		Size = UDim2.new(1, -46, 1, -66),
		ZIndex = 2,
	})
	-- shrink to fit the area (small screens), and keep fitting when the window changes size
	panel:SetAttribute("Fit", true)
	if parent:IsA("GuiObject") then
		parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if panel.Visible and not panel:GetAttribute("Closing") then
				(panel:FindFirstChildOfClass("UIScale") :: UIScale).Scale = fitScale(panel)
			end
		end)
	end
	return panel, body
end

local OPEN = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local FADE = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local CLOSE = TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

-- open with a fade and a little "pop"
function UI.pop(frame: GuiObject)
	frame:SetAttribute("Closing", nil)
	frame.Visible = true
	local scale = frame:FindFirstChildOfClass("UIScale") or UI.new("UIScale", { Parent = frame })
	local fit = fitScale(frame)
	scale.Scale = 0.9 * fit
	TweenService:Create(scale, OPEN, { Scale = fit }):Play()
	local card = frame:FindFirstChild("Card")
	if card and card:IsA("CanvasGroup") then
		card.GroupTransparency = 1
		TweenService:Create(card, FADE, { GroupTransparency = 0 }):Play()
	end
end

-- close with a quick fade and shrink, then hide
function UI.hide(frame: GuiObject)
	if not frame.Visible or frame:GetAttribute("Closing") then
		return
	end
	frame:SetAttribute("Closing", true)
	local scale = frame:FindFirstChildOfClass("UIScale") or UI.new("UIScale", { Parent = frame })
	TweenService:Create(scale, CLOSE, { Scale = 0.94 * fitScale(frame) }):Play()
	local card = frame:FindFirstChild("Card")
	if card and card:IsA("CanvasGroup") then
		TweenService:Create(card, CLOSE, { GroupTransparency = 1 }):Play()
	end
	task.delay(CLOSE.Time, function()
		if frame:GetAttribute("Closing") then -- not reopened meanwhile
			frame:SetAttribute("Closing", nil)
			frame.Visible = false
		end
	end)
end

-- ---------------------------------------------------------------- theme
-- Re-colours everything already on screen from the current palette to `palette` (Theme.UiKeys only), then makes
-- it the palette for anything created later. Colours are matched by value, so panels need no special code.
local COLOR_PROPS = { "BackgroundColor3", "TextColor3", "Color", "ScrollBarImageColor3", "PlaceholderColor3" }
local function same(a: Color3, b: Color3): boolean
	return math.abs(a.R - b.R) < 0.002 and math.abs(a.G - b.G) < 0.002 and math.abs(a.B - b.B) < 0.002
end
function UI.applyTheme(root: Instance, palette: { [string]: Color3 })
	local swap: { { from: Color3, to: Color3 } } = {}
	for _, k in Theme.UiKeys do
		local to = palette[k]
		if to and not same(UI.C[k], to) then
			table.insert(swap, { from = UI.C[k], to = to })
		end
	end
	if #swap == 0 then
		return
	end
	for _, d in root:GetDescendants() do
		if d:IsA("UIGradient") and d:GetAttribute("ThemeFrom") then
			local a, b = palette[d:GetAttribute("ThemeFrom") :: string], palette[d:GetAttribute("ThemeTo") :: string]
			if a and b then
				d.Color = ColorSequence.new(a, b)
			end
		elseif (d:IsA("GuiObject") or d:IsA("UIStroke")) and not d:GetAttribute("NoTheme")
			and not (d.Parent and d.Parent:GetAttribute("NoTheme")) then
			for _, prop in COLOR_PROPS do
				local ok, value = pcall(function()
					return (d :: any)[prop]
				end)
				if ok and typeof(value) == "Color3" then
					for _, s in swap do
						if same(value, s.from) then
							(d :: any)[prop] = s.to
							break
						end
					end
				end
			end
		end
	end
	for _, k in Theme.UiKeys do
		if palette[k] then
			UI.C[k] = palette[k]
		end
	end
end

return UI
