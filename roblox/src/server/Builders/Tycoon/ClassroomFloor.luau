--!strict
-- Foundations for the classroom: a raised slab with steps up to the door.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("ClassroomFloor")
	Kit.block(m, Vector3.new(24, 1, 20), Kit.at(origin, 0, 0.5, 0), C.Stone)
	Kit.block(m, Vector3.new(22, 0.2, 18), Kit.at(origin, 0, 1.1, 0), C.WoodLight)
	-- floorboard lines
	for x = -7.5, 7.5, 3 do -- (not at ±3: the door posts stand there)
		Kit.block(m, Vector3.new(0.15, 0.22, 17.8), Kit.at(origin, x, 1.12, 0), C.Wood)
	end
	-- steps at the door
	Kit.block(m, Vector3.new(8, 0.5, 2), Kit.at(origin, 0, 0.25, -11), C.Ice)
	return Kit.anchor(m, origin)
end
