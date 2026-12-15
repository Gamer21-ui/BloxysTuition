--!strict
-- Two long reading tables with green-shaded lamps and benches.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("ReadingTables")
	local y = 1.2
	for _, x in { -4, 4 } do
		local cf = Kit.at(origin, x, y, -2)
		Kit.block(m, Vector3.new(4, 0.4, 9), cf * CFrame.new(0, 3, 0), C.WoodLight)
		Kit.block(m, Vector3.new(3, 2.8, 0.5), cf * CFrame.new(0, 1.4, -3.8), C.Wood)
		Kit.block(m, Vector3.new(3, 2.8, 0.5), cf * CFrame.new(0, 1.4, 3.8), C.Wood)
		for _, bx in { -3, 3 } do
			Kit.block(m, Vector3.new(1.2, 1.6, 8), cf * CFrame.new(bx, 0.8, 0), C.Royal)
			for _, sz in { -2.5, 0, 2.5 } do -- three places on each bench, facing the table
				Kit.seat(m, cf * CFrame.new(bx, 1.6, sz) * CFrame.Angles(0, math.rad(if bx < 0 then -90 else 90), 0), 1.2, 1.6, "Bench")
			end
		end
		for _, z in { -2.5, 2.5 } do
			Kit.cylinder(m, 1.6, 0.25, cf * CFrame.new(0, 4, z), C.Gold)
			Kit.glow(Kit.block(m, Vector3.new(1.6, 0.5, 0.8), cf * CFrame.new(0, 4.9, z), C.Leaf), C.Good, 8, 0.7)
		end
	end
	return Kit.anchor(m, origin)
end
