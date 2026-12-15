--!strict
-- An eight-sided fountain with a two-tier centre, glowing water and spray.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("Fountain")
	-- octagonal rim from 8 blocks
	local r = 6
	for i = 0, 7 do
		local a = math.rad(i * 45)
		local cf = origin * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.9, -r)
		Kit.block(m, Vector3.new(2 * r * math.tan(math.rad(22.5)) + 0.4, 1.8, 1), cf, C.Ice)
		Kit.block(m, Vector3.new(2 * r * math.tan(math.rad(22.5)) + 0.6, 0.3, 1.3), cf * CFrame.new(0, 1, 0), C.Gold)
	end
	local water = Kit.cylinder(m, 1.2, 2 * r - 0.6, Kit.at(origin, 0, 0.8, 0), C.Glow, Enum.Material.Neon)
	water.Transparency = 0.35
	water.CanCollide = false
	Kit.cylinder(m, 0.4, 2 * r, Kit.at(origin, 0, 0.2, 0), C.Stone)
	-- centre column and bowls
	Kit.cylinder(m, 4, 1.4, Kit.at(origin, 0, 2.5, 0), C.Ice)
	Kit.cylinder(m, 0.6, 5, Kit.at(origin, 0, 4.4, 0), C.Ice)
	Kit.cylinder(m, 2.4, 0.8, Kit.at(origin, 0, 5.8, 0), C.Ice)
	Kit.cylinder(m, 0.5, 2.6, Kit.at(origin, 0, 7.1, 0), C.Ice)
	local top = Kit.lamp(Kit.glow(Kit.ball(m, 1, Kit.at(origin, 0, 7.8, 0), C.Glow), C.Glow, 18, 1.4))
	local spray = Instance.new("ParticleEmitter")
	spray.Color = ColorSequence.new(C.Glow)
	spray.LightEmission = 0.8
	spray.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.1) })
	spray.Transparency = NumberSequence.new(0.2, 1)
	spray.Speed = NumberRange.new(7, 9)
	spray.SpreadAngle = Vector2.new(25, 25)
	spray.Acceleration = Vector3.new(0, -18, 0)
	spray.Lifetime = NumberRange.new(0.9, 1.2)
	spray.Rate = 40
	spray.EmissionDirection = Enum.NormalId.Top
	spray.Parent = top
	return Kit.anchor(m, origin)
end
