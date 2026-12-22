--!strict
-- A comfy sofa for breaks: two cushions to sit on. Wall behind at +z; you sit facing -z.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("Sofa")
	local fabric = Enum.Material.Fabric
	Kit.block(m, Vector3.new(6, 1.2, 2.8), Kit.at(origin, 0, 0.8, 0), C.Steel, fabric)
	Kit.block(m, Vector3.new(6, 2.2, 0.7), Kit.at(origin, 0, 2.3, 1.05), C.Steel, fabric)
	for _, x in { -2.75, 2.75 } do
		Kit.block(m, Vector3.new(0.6, 1.9, 2.8), Kit.at(origin, x, 1.15, 0), C.Steel, fabric)
	end
	for i, x in { -1.25, 1.25 } do
		Kit.block(m, Vector3.new(2.3, 0.4, 2.1), Kit.at(origin, x, 1.6, -0.3), C.Glow, fabric)
		Kit.seat(m, Kit.at(origin, x, 1.8, -0.3), 2.2, 2, "Sofa")
		Kit.block(m, Vector3.new(1.2, 1, 0.4), Kit.at(origin, x + (if i == 1 then -0.4 else 0.4), 2.3, 0.55, if i == 1 then 8 else -8), C.Gold, fabric)
	end
	for _, x in { -2.7, 2.7 } do
		for _, z in { -1.2, 1.2 } do
			Kit.block(m, Vector3.new(0.3, 0.2, 0.3), Kit.at(origin, x, 0.1, z), C.Wood)
		end
	end
	return Kit.anchor(m, origin)
end
