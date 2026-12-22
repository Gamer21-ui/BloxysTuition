--!strict
-- A big leafy plant in a pot, for a corner of the flat.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("HousePlant")
	Kit.cylinder(m, 1.6, 1.8, Kit.at(origin, 0, 0.8, 0), C.WoodLight)
	Kit.cylinder(m, 0.2, 1.9, Kit.at(origin, 0, 1.65, 0), C.Wood)
	Kit.block(m, Vector3.new(0.25, 2.2, 0.25), Kit.at(origin, 0, 2.7, 0), C.Wood)
	local leaves = { { 0, 4.2, 0, 2.2 }, { 0.8, 3.6, 0.3, 1.6 }, { -0.7, 3.4, -0.4, 1.5 }, { 0.2, 3.3, -0.9, 1.4 }, { -0.4, 4.8, 0.5, 1.3 } }
	for i, l in leaves do
		Kit.ball(m, l[4], Kit.at(origin, l[1], l[2], l[3]), if i % 2 == 0 then C.LeafDark else C.Leaf, Enum.Material.Grass)
	end
	return Kit.anchor(m, origin)
end
