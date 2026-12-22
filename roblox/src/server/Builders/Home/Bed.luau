--!strict
-- A single bed with a headboard, pillow and duvet. Headboard against the wall at +z, foot towards -z.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("Bed")
	Kit.block(m, Vector3.new(4.4, 1, 8), Kit.at(origin, 0, 0.7, 0), C.Wood)
	Kit.block(m, Vector3.new(4.6, 3.6, 0.4), Kit.at(origin, 0, 1.8, 4.1), C.Wood)
	Kit.block(m, Vector3.new(4.6, 1.6, 0.4), Kit.at(origin, 0, 0.8, -4.1), C.Wood)
	Kit.block(m, Vector3.new(4.2, 0.6, 7.6), Kit.at(origin, 0, 1.5, 0), C.White, Enum.Material.Fabric)
	Kit.block(m, Vector3.new(3, 0.5, 1.2), Kit.at(origin, 0, 2.05, 3.1), C.Ice, Enum.Material.Fabric)
	Kit.block(m, Vector3.new(4.3, 0.35, 5.2), Kit.at(origin, 0, 1.95, -1.1), C.Sky, Enum.Material.Fabric)
	Kit.block(m, Vector3.new(4.32, 0.36, 0.6), Kit.at(origin, 0, 1.96, 1.2), C.White, Enum.Material.Fabric)
	return Kit.anchor(m, origin)
end
