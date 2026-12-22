--!strict
-- The study apartment's room (Shared/HomeCatalog "flat"): a wooden floor, pale walls with a doorway on the +x side
-- (facing the hub road), two windows, a flat roof with a skylight, a ceiling lamp, a porch light, a name sign over
-- the door (HomeService writes the owner's name on "NameSign") and a garden path out to the road.
-- origin = the middle of the floor's top; the room inside is 32 x 24 x 12.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HomeCatalog = require(ReplicatedStorage.Shared.HomeCatalog)
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

local WALL = C.Ice
local TRIM = C.Royal

return function(origin: CFrame): Model
	local m = Kit.model("Flat")
	local I = HomeCatalog.Inside
	local hw, hd, h = I.w / 2, I.d / 2, I.h -- 16, 12, 12
	local wx, wz = hw + 0.5, hd + 0.5 -- wall centre lines
	local function wall(sx: number, sy: number, sz: number, x: number, y: number, z: number)
		Kit.block(m, Vector3.new(sx, sy, sz), Kit.at(origin, x, y, z), WALL)
	end

	-- floor and skirting
	local below = HomeCatalog.Below
	Kit.block(m, Vector3.new(I.w + 2.4, below - 0.2, I.d + 2.4), Kit.at(origin, 0, -0.2 - (below - 0.2) / 2, 0), C.Stone) -- foundation
	Kit.block(m, Vector3.new(I.w + 2, 0.2, I.d + 2), Kit.at(origin, 0, -0.1, 0), C.WoodLight, Enum.Material.WoodPlanks)
	for _, z in { -hd + 0.1, hd - 0.1 } do
		Kit.block(m, Vector3.new(I.w, 0.5, 0.2), Kit.at(origin, 0, 0.25, z), C.Wood)
	end
	Kit.block(m, Vector3.new(0.2, 0.5, I.d), Kit.at(origin, -hw + 0.1, 0.25, 0), C.Wood)

	-- back wall (+z, facing the school): solid, the desk and PC stand against it
	wall(I.w + 2, h, 1, 0, h / 2, wz)
	-- front wall (-z, facing the hub) with a window at x -4..2, y 4..9
	wall(13, h, 1, -10.5, h / 2, -wz)
	wall(15, h, 1, 9.5, h / 2, -wz)
	wall(6, 4, 1, -1, 2, -wz)
	wall(6, 3, 1, -1, 10.5, -wz)
	Kit.glass(m, Vector3.new(6, 5, 0.3), Kit.at(origin, -1, 6.5, -wz))
	Kit.block(m, Vector3.new(6.4, 0.3, 1.4), Kit.at(origin, -1, 4, -wz), TRIM) -- sill
	-- left wall (-x) with a window at z 5..10
	wall(1, h, 18, -wx, h / 2, -4)
	wall(1, h, 3, -wx, h / 2, 11.5)
	wall(1, 4, 5, -wx, 2, 7.5)
	wall(1, 3, 5, -wx, 10.5, 7.5)
	Kit.glass(m, Vector3.new(0.3, 5, 5), Kit.at(origin, -wx, 6.5, 7.5))
	Kit.block(m, Vector3.new(1.4, 0.3, 5.4), Kit.at(origin, -wx, 4, 7.5), TRIM)
	-- right wall (+x) with the doorway at z -2.5..2.5, 8 high
	wall(1, h, 10.5, wx, h / 2, -7.75)
	wall(1, h, 10.5, wx, h / 2, 7.75)
	wall(1, h - 8, 5, wx, 8 + (h - 8) / 2, 0)
	for _, z in { -2.65, 2.65 } do
		Kit.block(m, Vector3.new(1.3, 8, 0.3), Kit.at(origin, wx, 4, z), TRIM) -- door frame
	end
	Kit.block(m, Vector3.new(1.3, 0.3, 5.6), Kit.at(origin, wx, 8.15, 0), TRIM)

	-- roof with a skylight over the middle, and a low parapet round the edge
	local rt = h + 0.4
	Kit.block(m, Vector3.new(13, 0.8, I.d + 2), Kit.at(origin, -10.5, rt, 0), C.Steel)
	Kit.block(m, Vector3.new(13, 0.8, I.d + 2), Kit.at(origin, 10.5, rt, 0), C.Steel)
	Kit.block(m, Vector3.new(8, 0.8, 10), Kit.at(origin, 0, rt, -8), C.Steel)
	Kit.block(m, Vector3.new(8, 0.8, 10), Kit.at(origin, 0, rt, 8), C.Steel)
	Kit.glass(m, Vector3.new(8, 0.3, 6), Kit.at(origin, 0, rt, 0))
	for _, z in { -(hd + 0.75), hd + 0.75 } do
		Kit.block(m, Vector3.new(I.w + 2.5, 1, 0.5), Kit.at(origin, 0, rt + 0.9, z), TRIM)
	end
	for _, x in { -(hw + 0.75), hw + 0.75 } do
		Kit.block(m, Vector3.new(0.5, 1, I.d + 2), Kit.at(origin, x, rt + 0.9, 0), TRIM)
	end

	-- ceiling lamp between the desk and the rug (dims by day: the skylight lights the room then)
	Kit.block(m, Vector3.new(0.2, 1.2, 0.2), Kit.at(origin, -4, h - 0.6, 3), C.Navy)
	Kit.glow(Kit.cylinder(m, 0.5, 2.4, Kit.at(origin, -4, h - 1.4, 3), C.Gold), C.Gold, 26, 1)

	-- outside: a step, a doormat, a porch light, the name sign and the path to the road
	Kit.block(m, Vector3.new(2, below, 6), Kit.at(origin, wx + 1.5, -below / 2, 0), C.Stone)
	Kit.block(m, Vector3.new(1.6, 0.06, 3), Kit.at(origin, wx - 1.6, 0.03, 0), C.Royal, Enum.Material.Fabric)
	Kit.lamp(Kit.glow(Kit.block(m, Vector3.new(0.4, 0.8, 0.8), Kit.at(origin, wx + 0.7, 7, -3.6), C.Gold), C.Gold, 12))
	local sign = Kit.block(m, Vector3.new(0.3, 1.6, 6.5), Kit.at(origin, wx + 0.65, 10, 0), C.Deep)
	sign.Name = "NameSign"
	Kit.label(sign, "Study Flat", Enum.NormalId.Right, C.White)
	local pathLen = HomeCatalog.RoadEdge - (wx + 2.5)
	-- (its top level with the hub road's, 0.1 above the plot's ground)
	Kit.block(m, Vector3.new(pathLen, below - 0.5, 4), Kit.at(origin, wx + 2.5 + pathLen / 2, -below + (below - 0.5) / 2, 0), C.Stone)
	return Kit.anchor(m, origin)
end
