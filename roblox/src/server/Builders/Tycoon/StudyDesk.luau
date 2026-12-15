--!strict
-- One desk, one chair, one lamp and a pile of books: where the comeback starts.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("StudyDesk")
	-- desk top and legs
	Kit.block(m, Vector3.new(5, 0.4, 2.6), Kit.at(origin, 0, 3, 0), C.WoodLight)
	for _, x in { -2.2, 2.2 } do
		for _, z in { -1, 1 } do
			Kit.block(m, Vector3.new(0.4, 2.8, 0.4), Kit.at(origin, x, 1.4, z), C.Wood)
		end
	end
	-- chair
	Kit.block(m, Vector3.new(1.8, 0.3, 1.8), Kit.at(origin, 0, 1.8, -2), C.Royal)
	Kit.block(m, Vector3.new(1.8, 2, 0.3), Kit.at(origin, 0, 2.8, -2.9), C.Royal)
	Kit.seat(m, Kit.at(origin, 0, 1.95, -2, 180), 1.8, 1.8, "Chair")
	for _, x in { -0.7, 0.7 } do
		for _, z in { -1.3, -2.7 } do
			Kit.block(m, Vector3.new(0.25, 1.7, 0.25), Kit.at(origin, x, 0.85, z), C.Navy)
		end
	end
	-- lamp
	Kit.cylinder(m, 0.2, 0.9, Kit.at(origin, 1.8, 3.3, 0.6), C.Navy)
	Kit.block(m, Vector3.new(0.2, 1.6, 0.2), Kit.at(origin, 1.8, 4, 0.6), C.Navy)
	Kit.glow(Kit.wedge(m, Vector3.new(1, 0.6, 1), Kit.at(origin, 1.8, 4.9, 0.6, 180), C.Glow), C.Glow, 10)
	-- books
	local colors = { C.Sky, C.Gold, C.Token }
	for i, col in colors do
		Kit.block(m, Vector3.new(1.4, 0.3, 1), Kit.at(origin, -1.5, 3.05 + i * 0.3, 0.4, i * 12), col)
	end
	-- open notebook
	Kit.block(m, Vector3.new(1.6, 0.1, 1.1), Kit.at(origin, 0.1, 3.25, -0.3), C.White)
	return Kit.anchor(m, origin)
end
