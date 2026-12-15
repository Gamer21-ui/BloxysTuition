--!strict
-- A round observatory: drum walls, a dome with a slot (cut with CSG where available)
-- and a telescope poking out.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("Observatory")
	Kit.cylinder(m, 1, 18, Kit.at(origin, 0, 0.5, 0), C.Stone)
	Kit.cylinder(m, 10, 15, Kit.at(origin, 0, 6, 0), C.Deep)
	Kit.cylinder(m, 0.8, 16, Kit.at(origin, 0, 11.4, 0), C.Gold)
	-- door
	Kit.block(m, Vector3.new(3.4, 6, 1), Kit.at(origin, 0, 4, -7.2), C.Navy)
	Kit.block(m, Vector3.new(4, 0.6, 1.2), Kit.at(origin, 0, 7.2, -7.3), C.Gold)
	-- windows round the drum
	for _, deg in { 60, 120, 240, 300 } do
		Kit.glow(Kit.block(m, Vector3.new(1.6, 2.4, 0.4), origin * CFrame.Angles(0, math.rad(deg), 0) * CFrame.new(0, 6.5, -7.45), C.Glow), C.Glow, 0)
	end
	-- dome with an observation slot
	local domeCenter = Kit.at(origin, 0, 11.8, 0)
	local dome = Kit.ball(m, 15, domeCenter, C.Ice)
	local slot = Kit.cutter(Vector3.new(2.6, 10, 9), domeCenter * CFrame.new(0, 3.5, -4) * CFrame.Angles(math.rad(-25), 0, 0))
	local base = Kit.cutter(Vector3.new(16, 8, 16), domeCenter * CFrame.new(0, -4, 0))
	Kit.subtract(dome, { slot, base })
	-- dome ribs
	for deg = 0, 315, 45 do
		Kit.block(m, Vector3.new(0.4, 0.4, 7.6), domeCenter * CFrame.Angles(0, math.rad(deg), 0) * CFrame.Angles(math.rad(45), 0, 0) * CFrame.new(0, 0, -3.8), C.Gold)
	end
	-- telescope
	local scope = domeCenter * CFrame.new(0, 2.5, -2) * CFrame.Angles(math.rad(35), math.rad(90), 0)
	Kit.rod(m, 9, 1.6, scope * CFrame.new(-2, 0, 0), C.Navy)
	Kit.rod(m, 1, 2, scope * CFrame.new(2.6, 0, 0), C.Gold)
	Kit.glow(Kit.rod(m, 0.2, 1.4, scope * CFrame.new(2.6 + 0.6, 0, 0), C.Glow))
	return Kit.anchor(m, origin)
end
