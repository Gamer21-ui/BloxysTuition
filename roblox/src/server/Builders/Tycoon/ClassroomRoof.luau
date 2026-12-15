--!strict
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("ClassroomRoof")
	-- ceiling slab, then a pitched roof with the ridge running left-right
	Kit.block(m, Vector3.new(24, 0.6, 20), Kit.at(origin, 0, 12.3, 0), C.Navy)
	Kit.gableRoof(m, 26, 22, 6, Kit.at(origin, 0, 12.6, 0), C.Royal)
	-- gable ends
	Kit.block(m, Vector3.new(26.4, 0.5, 0.5), Kit.at(origin, 0, 18.7, 0), C.Gold)
	-- chimney
	Kit.block(m, Vector3.new(2, 5, 2), Kit.at(origin, 8, 16, 4), C.Stone)
	Kit.block(m, Vector3.new(2.6, 0.5, 2.6), Kit.at(origin, 8, 18.7, 4), C.Gold)
	return Kit.anchor(m, origin)
end
