--!strict
-- A tall library hall: stone base, walls with arched windows (cut with CSG where available),
-- a pitched roof and a big front arch.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

local W, D, H = 24, 20, 14

-- cutters for a tall window with a round top: a block + a cylinder
local function archWindow(cf: CFrame): (Part, Part)
	local hole = Kit.cutter(Vector3.new(3, 6, 3), cf)
	local top = Kit.cutter(Vector3.new(3, 3, 3), cf * CFrame.new(0, 3, 0) * CFrame.Angles(0, math.rad(90), 0), Enum.PartType.Cylinder)
	return hole, top
end

return function(origin: CFrame): Model
	local m = Kit.model("LibraryHall")
	-- base and floor
	Kit.block(m, Vector3.new(W + 2, 1, D + 2), Kit.at(origin, 0, 0.5, 0), C.Stone)
	Kit.block(m, Vector3.new(W - 2, 0.2, D - 2), Kit.at(origin, 0, 1.1, 0), C.Wood)
	Kit.block(m, Vector3.new(8, 0.6, 3), Kit.at(origin, 0, 0.3, -D / 2 - 2), C.Ice)

	-- side walls with arched windows
	for _, side in { -1, 1 } do
		local x = side * (W / 2 - 0.5)
		local wall = Kit.block(m, Vector3.new(1, H, D), Kit.at(origin, x, 1 + H / 2, 0), C.Deep)
		local cutters: { BasePart } = {}
		for _, z in { -5, 0, 5 } do
			local wcf = Kit.at(origin, x, 1 + H * 0.5, z, 90)
			local a, b = archWindow(wcf)
			table.insert(cutters, a)
			table.insert(cutters, b)
			Kit.glass(m, Vector3.new(3, 6, 0.4), wcf)
			local round = Kit.glass(m, Vector3.new(0.4, 3, 3), wcf * CFrame.new(0, 3, 0) * CFrame.Angles(0, math.rad(90), 0))
			round.Shape = Enum.PartType.Cylinder
		end
		Kit.subtract(wall, cutters)
	end
	-- back wall
	Kit.block(m, Vector3.new(W, H, 1), Kit.at(origin, 0, 1 + H / 2, D / 2 - 0.5), C.Deep)
	-- front wall with a big arched doorway
	-- (built round the doorway, 6 wide and 7 high, so it stays open even where the arch cut can't be made)
	local fz = -D / 2 + 0.5
	local side = (W - 6) / 2
	Kit.block(m, Vector3.new(side, H, 1), Kit.at(origin, -(3 + side / 2), 1 + H / 2, fz), C.Deep)
	Kit.block(m, Vector3.new(side, H, 1), Kit.at(origin, 3 + side / 2, 1 + H / 2, fz), C.Deep)
	local head = Kit.block(m, Vector3.new(6, H - 7, 1), Kit.at(origin, 0, 8 + (H - 7) / 2, fz), C.Deep)
	local doorTop = Kit.cutter(Vector3.new(3, 6, 6), Kit.at(origin, 0, 1 + 7, fz) * CFrame.Angles(0, math.rad(90), 0), Enum.PartType.Cylinder)
	Kit.subtract(head, { doorTop })
	-- columns either side of the door
	for _, x in { -5, 5 } do
		Kit.cylinder(m, H, 1.6, Kit.at(origin, x, 1 + H / 2, -D / 2 - 0.4), C.Ice)
		Kit.block(m, Vector3.new(2.2, 0.6, 2.2), Kit.at(origin, x, 1 + H, -D / 2 - 0.4), C.Gold)
	end
	-- roof
	Kit.block(m, Vector3.new(W + 1, 0.6, D + 1), Kit.at(origin, 0, 1 + H + 0.3, 0), C.Navy)
	Kit.gableRoof(m, W + 2, D + 2, 5, Kit.at(origin, 0, 1 + H + 0.6, 0), C.Royal)
	local sign = Kit.block(m, Vector3.new(10, 1.6, 0.4), Kit.at(origin, 0, 1 + H - 1.6, -D / 2 - 0.2), C.Navy)
	Kit.label(sign, "LIBRARY", Enum.NormalId.Front, C.Gold)
	Kit.place(m, "library", Kit.at(origin, -3, 3.5, 6))
	return Kit.anchor(m, origin)
end
