--!strict
-- A giant globe on a stand: blue ball, blocky "continents", a gold ring. It turns slowly
-- (the spin script is added by TycoonService for any model with a "Spin" attribute).
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("GiantGlobe")
	Kit.cylinder(m, 1, 6, Kit.at(origin, 0, 0.5, 0), C.Stone)
	Kit.cylinder(m, 1, 4.6, Kit.at(origin, 0, 1.4, 0), C.Gold)
	Kit.cylinder(m, 3, 1, Kit.at(origin, 0, 3.4, 0), C.Navy)
	local globe = Kit.model("Globe", m)
	local center = Kit.at(origin, 0, 8, 0) * CFrame.Angles(0, 0, math.rad(23))
	Kit.ball(globe, 7, center, C.Royal)
	local land = {
		{ 2.2, 1.8, 2.0, 2.2 }, { -2.6, 0.6, 1.6, 1.8 }, { 0.5, -2.4, 2.4, 1.6 },
		{ -1.2, 2.6, 1.4, 1.2 }, { 2.8, -1.2, 1.6, 1.4 }, { -0.5, 0.2, 1.8, 1.8 },
	}
	for i, l in land do
		local dir = CFrame.Angles(math.rad(l[2] * 20), math.rad(i * 60), 0)
		Kit.block(globe, Vector3.new(l[3], l[4], 0.8), center * dir * CFrame.new(0, 0, -3.2), C.Leaf)
	end
	Kit.rod(globe, 9, 0.3, center * CFrame.Angles(0, 0, math.rad(90)), C.Gold)
	local ring = Kit.model("Ring", m)
	for i = 0, 11 do
		local a = math.rad(i * 30)
		Kit.block(ring, Vector3.new(0.4, 1.95, 0.4), center * CFrame.Angles(0, 0, a) * CFrame.new(0, 4.3, 0) * CFrame.Angles(0, math.rad(90), 0), C.Gold)
	end
	globe:SetAttribute("Spin", 8) -- degrees per second
	return Kit.anchor(m, origin)
end
