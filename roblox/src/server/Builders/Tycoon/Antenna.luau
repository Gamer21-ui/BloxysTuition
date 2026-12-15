--!strict
-- A lattice mast and a satellite dish on the tech block roof (roof top is at y = 14).
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("Antenna")
	local base = Kit.at(origin, 6, 14, 4)
	Kit.block(m, Vector3.new(4, 0.6, 4), base * CFrame.new(0, 0.3, 0), C.Steel)
	-- lattice mast: four legs and cross bars
	for _, p in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		Kit.block(m, Vector3.new(0.3, 14, 0.3), base * CFrame.new(p[1] * 0.8, 7.5, p[2] * 0.8), C.Ice)
	end
	for h = 2, 13, 2.5 do
		Kit.block(m, Vector3.new(1.9, 0.2, 0.2), base * CFrame.new(0, h, -0.8), C.Ice)
		Kit.block(m, Vector3.new(1.9, 0.2, 0.2), base * CFrame.new(0, h, 0.8), C.Ice)
		Kit.block(m, Vector3.new(0.2, 0.2, 1.9), base * CFrame.new(-0.8, h, 0), C.Ice)
		Kit.block(m, Vector3.new(0.2, 0.2, 1.9), base * CFrame.new(0.8, h, 0), C.Ice)
	end
	Kit.cylinder(m, 4, 0.2, base * CFrame.new(0, 16.5, 0), C.Ice)
	local tip = Kit.glow(Kit.ball(m, 0.8, base * CFrame.new(0, 18.7, 0), C.Danger), C.Danger, 12)
	tip:SetAttribute("Blink", 1)
	-- dish
	local dishCf = Kit.at(origin, -5, 14, 2) * CFrame.new(0, 3, 0) * CFrame.Angles(math.rad(-35), math.rad(200), 0)
	Kit.block(m, Vector3.new(0.6, 3, 0.6), Kit.at(origin, -5, 15.5, 2), C.Steel)
	local dish = Kit.cylinder(m, 0.5, 5, dishCf, C.Ice)
	dish.Shape = Enum.PartType.Cylinder
	Kit.cylinder(m, 1.6, 0.3, dishCf * CFrame.new(0, 1, 0), C.Steel)
	Kit.glow(Kit.ball(m, 0.5, dishCf * CFrame.new(0, 1.9, 0), C.Glow))
	return Kit.anchor(m, origin)
end
