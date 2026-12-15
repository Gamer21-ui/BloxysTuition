--!strict
-- A modern tech block: glass front, steel frame, a glowing stripe and a flat roof.
local Kit = require(script.Parent.Parent.Kit)
local Shell = require(script.Parent.Parent.Shell)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("TechBlock")
	Kit.block(m, Vector3.new(25, 1, 21), Kit.at(origin, 0, 0.5, 0), C.Stone)
	Kit.block(m, Vector3.new(22, 0.2, 18), Kit.at(origin, 0, 1.1, 0), C.Navy)
	Kit.block(m, Vector3.new(10, 0.5, 2), Kit.at(origin, 0, 0.25, -11.5), C.Ice)
	Shell(m, origin * CFrame.new(0, 1, 0), 24, 20, 12, { wall = C.Royal, trim = C.Glow, windows = 2, glassFront = true })
	-- automatic doors: the open doorway in the glass front, marked with glowing posts
	Kit.glow(Kit.block(m, Vector3.new(0.4, 8, 0.4), Kit.at(origin, -3.5, 5, -10.4), C.Glow), C.Glow, 8)
	Kit.glow(Kit.block(m, Vector3.new(0.4, 8, 0.4), Kit.at(origin, 3.5, 5, -10.4), C.Glow), C.Glow, 8)
	-- roof
	-- roof overhangs the trim band (which ends at 12.6 / 10.5) so their edges don't share a plane
	Kit.block(m, Vector3.new(25.8, 1, 21.8), Kit.at(origin, 0, 13.5, 0), C.Navy)
	Kit.glow(Kit.block(m, Vector3.new(26.1, 0.3, 22.1), Kit.at(origin, 0, 13.05, 0), C.Sky))
	local sign = Kit.block(m, Vector3.new(10, 1.8, 0.4), Kit.at(origin, 0, 15, -10.2), C.Night)
	Kit.label(sign, "TECH BLOCK", Enum.NormalId.Front, C.Glow)
	Kit.place(m, "tech", Kit.at(origin, 0, 4, 4.5))
	return Kit.anchor(m, origin)
end
