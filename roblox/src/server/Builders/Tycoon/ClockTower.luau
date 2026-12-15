--!strict
-- A tall clock tower: stone base, a hollow shaft you can walk into (a tall room under the clock), four glowing
-- clock faces, a belfry and a spire.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("ClockTower")
	local S = 10 -- shaft width: the room inside is about 13 studs across once built
	Kit.block(m, Vector3.new(S + 2, 2, S + 2), Kit.at(origin, 0, 1, 0), C.Stone)
	Kit.block(m, Vector3.new(7, 1, 1.5), Kit.at(origin, 0, 0.5, -S / 2 - 1.75), C.Ice) -- step up to the door
	-- shaft walls (0.8 thick) with a doorway in the front, 5 wide and 6 high, framed in gold
	local t, dw, dh = 0.8, 5, 6
	Kit.block(m, Vector3.new(S, 24, t), Kit.at(origin, 0, 14, S / 2 - t / 2), C.Deep)
	Kit.block(m, Vector3.new(t, 24, S - 2 * t), Kit.at(origin, -S / 2 + t / 2, 14, 0), C.Deep)
	Kit.block(m, Vector3.new(t, 24, S - 2 * t), Kit.at(origin, S / 2 - t / 2, 14, 0), C.Deep)
	local fz = -S / 2 + t / 2
	local side = (S - dw) / 2
	Kit.block(m, Vector3.new(side, 24, t), Kit.at(origin, -(dw / 2 + side / 2), 14, fz), C.Deep)
	Kit.block(m, Vector3.new(side, 24, t), Kit.at(origin, dw / 2 + side / 2, 14, fz), C.Deep)
	Kit.block(m, Vector3.new(dw, 24 - dh, t), Kit.at(origin, 0, 2 + dh + (24 - dh) / 2, fz), C.Deep)
	-- frame stands 0.1 into the doorway and below the wall, so no face shares a plane with the wall's
	Kit.block(m, Vector3.new(dw + 1, 0.9, t + 0.4), Kit.at(origin, 0, 2 + dh + 0.35, fz), C.Gold)
	for _, sx in { -1, 1 } do
		Kit.block(m, Vector3.new(0.7, dh - 0.1, t + 0.4), Kit.at(origin, sx * (dw / 2 + 0.25), 2 + (dh - 0.1) / 2 + 0.05, fz), C.Gold)
	end
	Kit.block(m, Vector3.new(S - 0.4, 0.2, S - 0.4), Kit.at(origin, 0, 2.1, 0), C.Wood) -- floor inside
	Kit.glow(Kit.block(m, Vector3.new(1.2, 0.4, 1.2), Kit.at(origin, 0, 25.6, 0), C.Gold), C.Gold, 18) -- light in the roof
	Kit.place(m, "clock_tower", Kit.at(origin, 0, 4.5, 0.5))
	-- corner pilasters
	for _, x in { -S / 2, S / 2 } do
		for _, z in { -S / 2, S / 2 } do
			Kit.block(m, Vector3.new(1, 24, 1), Kit.at(origin, x, 14, z), C.Royal)
		end
	end
	Kit.block(m, Vector3.new(S + 1.4, 1, S + 1.4), Kit.at(origin, 0, 26.5, 0), C.Gold) -- wider than the corner posts
	-- clock section with faces on all four sides
	Kit.block(m, Vector3.new(8, 8, 8), Kit.at(origin, 0, 31, 0), C.Navy)
	local clock = Kit.model("Clock", m)
	for i = 0, 3 do
		local face = origin * CFrame.new(0, 31, 0) * CFrame.Angles(0, math.rad(i * 90), 0) * CFrame.new(0, 0, -4.1)
		local disc = Kit.glow(Kit.rod(m, 0.3, 6.4, face * CFrame.Angles(0, math.rad(90), 0), C.Ice), C.White, 0)
		disc.Material = Enum.Material.Neon
		Kit.rod(m, 0.25, 7, face * CFrame.new(0, 0, 0.05) * CFrame.Angles(0, math.rad(90), 0), C.Gold)
		-- hands showing ten past ten
		local hour = Kit.block(clock, Vector3.new(0.35, 2, 0.15), face * CFrame.Angles(0, 0, math.rad(60)) * CFrame.new(0, 0.8, -0.25), C.Night)
		local minute = Kit.block(clock, Vector3.new(0.25, 2.8, 0.15), face * CFrame.Angles(0, 0, math.rad(-60)) * CFrame.new(0, 1.2, -0.3), C.Night)
		hour.Name = "Hour"
		minute.Name = "Minute"
	end
	-- belfry with arches
	Kit.block(m, Vector3.new(8.6, 0.6, 8.6), Kit.at(origin, 0, 35.3, 0), C.Gold)
	for _, x in { -3.6, 3.6 } do
		for _, z in { -3.6, 3.6 } do
			Kit.block(m, Vector3.new(1, 5, 1), Kit.at(origin, x, 38, z), C.Deep)
		end
	end
	Kit.cylinder(m, 2.4, 3, Kit.at(origin, 0, 37.5, 0), C.Gold)
	Kit.block(m, Vector3.new(8.6, 0.8, 8.6), Kit.at(origin, 0, 40.8, 0), C.Royal)
	-- spire: four wedges, tall sides in the middle, sloping down to each edge
	local spire = Kit.at(origin, 0, 41.2, 0)
	for i = 0, 3 do
		Kit.wedge(m, Vector3.new(8.6, 8, 4.3), spire * CFrame.Angles(0, math.rad(i * 90), 0) * CFrame.new(0, 4, -2.15), C.Royal)
	end
	Kit.cylinder(m, 3, 0.3, Kit.at(origin, 0, 50.7, 0), C.Gold)
	Kit.lamp(Kit.glow(Kit.ball(m, 0.9, Kit.at(origin, 0, 52.4, 0), C.Gold), C.Gold, 20))
	return Kit.anchor(m, origin)
end
