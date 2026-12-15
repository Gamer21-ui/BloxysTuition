--!strict
-- Confetti, kept for real wins only (a milestone such as finishing the whole school).
local TweenService = game:GetService("TweenService")

local UI = require(script.Parent.Kit)

local Celebrate = {}

local layer: Frame

function Celebrate.mount(gui: ScreenGui)
	layer = UI.new("Frame", { Parent = gui, Name = "Confetti", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20 })
end

function Celebrate.burst()
	local colors = { UI.C.Gold, UI.C.Sky, UI.C.Glow, UI.C.Token, UI.C.Good, UI.C.White }
	local rng = Random.new()
	for _ = 1, 70 do
		local size = rng:NextInteger(6, 12)
		local piece = UI.new("Frame", {
			Parent = layer,
			BackgroundColor3 = colors[rng:NextInteger(1, #colors)],
			BorderSizePixel = 0,
			Position = UDim2.new(rng:NextNumber(0.05, 0.95), 0, 0, -20),
			Size = UDim2.fromOffset(size, size * 0.6),
			Rotation = rng:NextNumber(0, 360),
			ZIndex = 20,
		})
		piece:SetAttribute("NoTheme", true)
		local t = rng:NextNumber(1.8, 3)
		TweenService:Create(piece, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.new(piece.Position.X.Scale + rng:NextNumber(-0.15, 0.15), 0, 1, 20),
			Rotation = piece.Rotation + rng:NextNumber(-540, 540),
		}):Play()
		task.delay(t, function()
			piece:Destroy()
		end)
	end
end

return Celebrate
