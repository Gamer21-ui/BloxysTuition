--!strict
local Kit = require(script.Parent.Parent.Kit)
local Shell = require(script.Parent.Parent.Shell)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("ClassroomWalls")
	Shell(m, origin * CFrame.new(0, 1, 0), 24, 20, 11, { wall = C.Deep, trim = C.Gold, windows = 2 })
	local sign = Kit.block(m, Vector3.new(8, 1.6, 0.4), Kit.at(origin, 0, 11, -10.4), C.Navy)
	Kit.label(sign, "CLASSROOM", Enum.NormalId.Front, C.Gold)
	Kit.place(m, "classroom", Kit.at(origin, 2, 3.5, 6))
	return Kit.anchor(m, origin)
end
