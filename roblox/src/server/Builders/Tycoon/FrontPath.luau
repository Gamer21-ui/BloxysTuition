--!strict
-- Stone path from the plot gate to the courtyard: slabs with a gold edge every few metres.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("FrontPath")
	-- 74 long here: scaled by the campus (x1.5) it runs from the gate (plot edge) to the courtyard
	Kit.block(m, Vector3.new(8, 0.4, 74), Kit.at(origin, 0, 0.2, 0), C.Stone)
	for z = -33, 33, 6 do
		Kit.block(m, Vector3.new(7.2, 0.5, 5.2), Kit.at(origin, 0, 0.3, z), C.Ice)
	end
	Kit.block(m, Vector3.new(0.6, 0.6, 74), Kit.at(origin, -4.3, 0.3, 0), C.Gold)
	Kit.block(m, Vector3.new(0.6, 0.6, 74), Kit.at(origin, 4.3, 0.3, 0), C.Gold)
	-- gate posts at the plot edge
	for _, x in { -5.5, 5.5 } do
		Kit.block(m, Vector3.new(1.6, 6, 1.6), Kit.at(origin, x, 3, -37), C.Royal)
		Kit.block(m, Vector3.new(2.2, 0.6, 2.2), Kit.at(origin, x, 6.3, -37), C.Gold)
	end
	return Kit.anchor(m, origin)
end
