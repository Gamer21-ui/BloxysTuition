--!strict
-- Glowing tanks along the lab's back wall, with bubbles and something floating in each.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("SpecimenTanks")
	local y = 1.2
	for i, col in { C.Good, C.Glow, C.Token, C.Sky } do
		local cf = Kit.at(origin, -7.5 + (i - 1) * 5, y, 7.6)
		Kit.cylinder(m, 0.8, 3.4, cf * CFrame.new(0, 0.4, 0), C.Navy)
		local liquid = Kit.cylinder(m, 5, 2.8, cf * CFrame.new(0, 3.3, 0), col, Enum.Material.Neon)
		liquid.Transparency = 0.45
		Kit.cylinder(m, 5.2, 3, cf * CFrame.new(0, 3.3, 0), C.Ice, Enum.Material.Glass).Transparency = 0.7
		Kit.cylinder(m, 0.6, 3.4, cf * CFrame.new(0, 6.1, 0), C.Navy)
		Kit.ball(m, 0.9, cf * CFrame.new(0.2, 3.2, 0), C.Night)
		local light = Instance.new("PointLight")
		light.Color = col
		light.Range = 8
		light.Brightness = 1
		light.Parent = liquid
		local bubbles = Instance.new("ParticleEmitter")
		bubbles.Color = ColorSequence.new(C.White)
		bubbles.Size = NumberSequence.new(0.15)
		bubbles.Speed = NumberRange.new(1, 2)
		bubbles.Rate = 4
		bubbles.Lifetime = NumberRange.new(1.5, 2.2)
		bubbles.EmissionDirection = Enum.NormalId.Right -- cylinders stand on their side axis
		bubbles.SpreadAngle = Vector2.new(15, 15)
		bubbles.LightEmission = 0.6
		bubbles.Parent = liquid
	end
	return Kit.anchor(m, origin)
end
