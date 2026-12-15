--!strict
-- The Great Hall: a raised stone platform, a row of columns, a triangular pediment and a dome.
local Kit = require(script.Parent.Parent.Kit)
local Shell = require(script.Parent.Parent.Shell)
local C = Kit.C

local W, D, H = 28, 18, 14

return function(origin: CFrame): Model
	local m = Kit.model("GreatHall")
	-- stepped platform
	Kit.block(m, Vector3.new(W + 4, 1, D + 6), Kit.at(origin, 0, 0.5, -1), C.Stone)
	Kit.block(m, Vector3.new(W + 2, 1, D + 4), Kit.at(origin, 0, 1.5, -1), C.Ice)
	Kit.block(m, Vector3.new(W - 2, 0.2, D - 2), Kit.at(origin, 0, 2.1, 0), C.Wood)
	Shell(m, origin * CFrame.new(0, 2, 0), W, D, H, { wall = C.Deep, trim = C.Gold, windows = 2, doorWidth = 8, doorHeight = 10 })
	-- portico columns: two each side, so the doorway (8 wide) and the GREAT HALL sign (12 wide) stay clear
	for _, x in { -W / 2 + 2, -7.6, 7.6, W / 2 - 2 } do
		Kit.cylinder(m, H, 1.6, Kit.at(origin, x, 2 + H / 2, -D / 2 - 2.5), C.Ice)
		Kit.block(m, Vector3.new(2.2, 0.6, 2.2), Kit.at(origin, x, 2.3, -D / 2 - 2.5), C.Gold)
		Kit.block(m, Vector3.new(2.2, 0.6, 2.2), Kit.at(origin, x, 2 + H - 0.3, -D / 2 - 2.5), C.Gold)
	end
	-- roof slab over walls and portico
	Kit.block(m, Vector3.new(W + 2, 1, D + 5), Kit.at(origin, 0, 2 + H + 0.5, -1.5), C.Navy)
	-- pediment: two thin wedges, tall sides meeting in the middle, forming a triangle above the columns
	local ped = Kit.at(origin, 0, 2 + H + 1, -D / 2 - 3.5)
	Kit.wedge(m, Vector3.new(1, 5, W / 2 + 1), ped * CFrame.new(-(W / 4 + 0.5), 2.5, 0) * CFrame.Angles(0, math.rad(90), 0), C.Royal)
	Kit.wedge(m, Vector3.new(1, 5, W / 2 + 1), ped * CFrame.new(W / 4 + 0.5, 2.5, 0) * CFrame.Angles(0, math.rad(-90), 0), C.Royal)
	Kit.block(m, Vector3.new(W + 2, 0.6, 1.2), ped * CFrame.new(0, 0.3, 0), C.Gold)
	-- roof behind the pediment
	Kit.gableRoof(m, W + 2, D + 2, 5, Kit.at(origin, 0, 2 + H + 1, 1), C.Royal)
	-- dome on a drum
	Kit.cylinder(m, 2, 9, Kit.at(origin, 0, 2 + H + 6.5, 1), C.Ice)
	Kit.ball(m, 9, Kit.at(origin, 0, 2 + H + 7.5, 1), C.Sky)
	Kit.cylinder(m, 1.6, 0.4, Kit.at(origin, 0, 2 + H + 12.6, 1), C.Gold)
	Kit.lamp(Kit.glow(Kit.ball(m, 1, Kit.at(origin, 0, 2 + H + 13.6, 1), C.Gold), C.Gold, 14))
	local sign = Kit.block(m, Vector3.new(12, 1.8, 0.4), Kit.at(origin, 0, 2 + H - 2, -D / 2 - 0.2), C.Navy)
	Kit.label(sign, "GREAT HALL", Enum.NormalId.Front, C.Gold)
	Kit.place(m, "great_hall", Kit.at(origin, 0, 5, 5.5))
	return Kit.anchor(m, origin)
end
