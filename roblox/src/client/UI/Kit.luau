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

function UI.button(text: string, color: Color3?, onClick: (() -> ())?, props: Props?): TextButton
	local p: Props = {
		Text = text,
		BackgroundColor3 = color or UI.C.Sky,
		TextColor3 = UI.C.White,
		Font = UI.F.Bold,
		TextSize = 16,
		AutoButtonColor = true,
		Size = UDim2.new(0, 120, 0, 36),
	}
	for k, v in (props or {}) :: Props do
		p[k] = v
	end
	local b = UI.new("TextButton", p, { UI.corner(8) })
	if onClick then
		b.Activated:Connect(onClick)
	end
	return b
end

-- A centred panel with a title bar and a close button. Returns the panel and its body frame.
function UI.panel(parent: Instance, title: string, size: UDim2, onClose: () -> ()): (Frame, Frame)
	local panel = UI.new("Frame", {
		Name = title,
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = size,
		BackgroundColor3 = UI.C.Night,
		BackgroundTransparency = 0.05,
		Visible = false,
	}, { UI.corner(14), UI.stroke(UI.C.Royal, 2), UI.new("UISizeConstraint", { MaxSize = Vector2.new(size.X.Offset > 0 and size.X.Offset or 900, 640) }) })
	UI.text({
		Parent = panel,
		Text = title,
		Font = UI.F.Title,
		TextSize = 22,
		TextColor3 = UI.C.White,
		Position = UDim2.fromOffset(18, 12),
		Size = UDim2.new(1, -70, 0, 30),
	})
	local closeButton = UI.button("X", UI.C.Danger, onClose, { Parent = panel, Name = "Close", Size = UDim2.fromOffset(34, 34), Position = UDim2.new(1, -46, 0, 10), ZIndex = 5 })
	closeButton.TextSize = 18
	local body = UI.new("Frame", {
		Parent = panel,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 52),
		Size = UDim2.new(1, -36, 1, -66),
	})
	return panel, body
end

function UI.pop(frame: GuiObject)
	frame.Visible = true
	local scale = frame:FindFirstChildOfClass("UIScale") or UI.new("UIScale", { Parent = frame })
	scale.Scale = 0.92
	TweenService:Create(scale, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

return UI
