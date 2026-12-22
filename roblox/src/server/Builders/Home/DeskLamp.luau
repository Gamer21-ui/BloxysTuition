--!strict
-- A desk lamp for the flat's study desk (stands on HomeDesk: same origin). Warm light, brighter at night.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("DeskLamp")
	Kit.cylinder(m, 0.15, 0.8, Kit.at(origin, 1.9, 3.23, 0.7), C.Navy)
	Kit.block(m, Vector3.new(0.12, 1.3, 0.12), Kit.at(origin, 1.9, 3.9, 0.7), C.Navy)
	Kit.block(m, Vector3.new(0.12, 0.12, 1), Kit.at(origin, 1.9, 4.55, 0.25), C.Navy)
	Kit.block(m, Vector3.new(0.8, 0.45, 0.8), Kit.at(origin, 1.9, 4.4, -0.25), C.Gold)
	Kit.glow(Kit.block(m, Vector3.new(0.6, 0.1, 0.6), Kit.at(origin, 1.9, 4.13, -0.25), C.Gold), C.Gold, 10, 1.4)
	return Kit.anchor(m, origin)
end
