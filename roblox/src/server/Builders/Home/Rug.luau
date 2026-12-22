--!strict
-- A soft rug for the middle of the flat, with a border.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("Rug")
	Kit.block(m, Vector3.new(10, 0.06, 7), Kit.at(origin, 0, 0.03, 0), C.Royal, Enum.Material.Fabric)
	Kit.block(m, Vector3.new(8.8, 0.07, 5.8), Kit.at(origin, 0, 0.04, 0), C.Steel, Enum.Material.Fabric)
	Kit.block(m, Vector3.new(6, 0.08, 3), Kit.at(origin, 0, 0.05, 0), C.Gold, Enum.Material.Fabric)
	return Kit.anchor(m, origin)
end
