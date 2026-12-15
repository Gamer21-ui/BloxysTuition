--!strict
-- A round observatory: a walk-in twelve-sided drum, a dome with a slot (cut with CSG where available)
-- and a telescope poking out.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("Observatory")
	Kit.cylinder(m, 1, 18, Kit.at(origin, 0, 0.5, 0), C.Stone)
	-- drum: a twelve-sided wall you can walk into, with the doorway in the front side (4 wide, 6 high)
	local R = 7.5 * math.cos(math.pi / 12) -- distance to the middle of each side
	local t = 0.8
	local side = 2 * R * math.tan(math.pi / 12) + 0.1
	for k = 0, 11 do
		local around = origin * CFrame.Angles(0, math.rad(k * 30), 0)
		if k == 0 then
			Kit.block(m, Vector3.new(side, 4, t), around * CFrame.new(0, 9, -R + t / 2), C.Deep) -- above the door
			Kit.block(m, Vector3.new(side + 0.6, 0.6, t + 0.4), around * CFrame.new(0, 7.2, -R + t / 2), C.Gold) -- lintel
		else
			Kit.block(m, Vector3.new(side, 10, t), around * CFrame.new(0, 6, -R + t / 2), C.Deep)
		end
	end
	Kit.cylinder(m, 0.2, 13.4, Kit.at(origin, 0, 1.1, 0), C.Navy) -- floor inside
	Kit.cylinder(m, 0.8, 16, Kit.at(origin, 0, 11.4, 0), C.Gold)
	-- windows round the drum
	for _, deg in { 60, 120, 240, 300 } do
		Kit.glow(Kit.block(m, Vector3.new(1.6, 2.4, 0.4), origin * CFrame.Angles(0, math.rad(deg), 0) * CFrame.new(0, 6.5, -R - 0.1), C.Glow), C.Glow, 0)
	end
	Kit.glow(Kit.ball(m, 1, Kit.at(origin, 0, 10.3, 0), C.Glow), C.Glow, 16) -- a light under the dome
	Kit.place(m, "observatory", Kit.at(origin, 0, 3.5, 0))
	-- dome with an observation slot
	local domeCenter = Kit.at(origin, 0, 11.8, 0)
	local dome = Kit.ball(m, 15, domeCenter, C.Ice)
	local slot = Kit.cutter(Vector3.new(2.6, 10, 9), domeCenter * CFrame.new(0, 3.5, -4) * CFrame.Angles(math.rad(-25), 0, 0))
	local base = Kit.cutter(Vector3.new(16, 8, 16), domeCenter * CFrame.new(0, -4, 0))
	-- (no collisions: if the cut can't be made, the full ball must not block the room below)
	Kit.subtract(dome, { slot, base }).CanCollide = false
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
