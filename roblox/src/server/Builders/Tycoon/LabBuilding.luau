--!strict
-- The science block: flat roof, a strip of high windows, a hazard-stripe door and roof vents.
local Kit = require(script.Parent.Parent.Kit)
local Shell = require(script.Parent.Parent.Shell)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("LabBuilding")
	Kit.block(m, Vector3.new(25, 1, 21), Kit.at(origin, 0, 0.5, 0), C.Stone)
	Kit.block(m, Vector3.new(22, 0.2, 18), Kit.at(origin, 0, 1.1, 0), C.Ice)
	Kit.block(m, Vector3.new(8, 0.5, 2), Kit.at(origin, 0, 0.25, -11.5), C.Ice)
	Shell(m, origin * CFrame.new(0, 1, 0), 24, 20, 12, { wall = C.Steel, trim = C.Glow, windows = 3 })
	-- roof overhangs the trim band so their edges don't share a plane (that flickers)
	Kit.block(m, Vector3.new(25.8, 1, 21.8), Kit.at(origin, 0, 13.5, 0), C.Navy)
	Kit.block(m, Vector3.new(26.2, 0.6, 22.2), Kit.at(origin, 0, 14.2, 0), C.Royal)
	-- roof vents
	for _, x in { -6, 0, 6 } do
		Kit.cylinder(m, 2.4, 1.6, Kit.at(origin, x, 15.7, 5), C.Ice)
		Kit.cylinder(m, 0.4, 2.2, Kit.at(origin, x, 17, 5), C.Navy)
	end
	local sign = Kit.block(m, Vector3.new(8, 1.6, 0.4), Kit.at(origin, 0, 11.8, -10.4), C.Navy)
	Kit.label(sign, "SCIENCE", Enum.NormalId.Front, C.Glow)
	-- a beaker logo above the sign
	Kit.glow(Kit.cylinder(m, 1.2, 1.4, Kit.at(origin, 7, 11.8, -10.6), C.Good))
	Kit.place(m, "science", Kit.at(origin, 0, 4.6, -4.8)) -- at the front edge of the front bench
	return Kit.anchor(m, origin)
end
