--!strict
-- A pin board on the wall above the desk: a weekly timetable and sticky notes. Wall behind at +z.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("RevisionWall")
	local z = 0.35
	Kit.block(m, Vector3.new(6.4, 3.8, 0.15), Kit.at(origin, 0, 6.6, z), C.WoodLight)
	Kit.block(m, Vector3.new(6, 3.4, 0.1), Kit.at(origin, 0, 6.6, z - 0.1), Color3.fromRGB(176, 132, 92), Enum.Material.Sand)
	-- the timetable: a white sheet with a grid of coloured lessons
	Kit.block(m, Vector3.new(2.6, 2.2, 0.05), Kit.at(origin, -1.5, 6.6, z - 0.18), C.White)
	local lessons = { C.Sky, C.Gold, C.Good, C.Token, C.Danger }
	for col = 0, 4 do
		for row = 0, 3 do
			if (col + row) % 3 ~= 2 then
				Kit.block(m, Vector3.new(0.4, 0.35, 0.04), Kit.at(origin, -2.5 + col * 0.5, 7.3 - row * 0.45, z - 0.22), lessons[(col + row) % #lessons + 1])
			end
		end
	end
	-- sticky notes, a little tilted
	local notes = {
		{ x = 0.6, y = 7.4, c = C.Gold, tilt = 6 }, { x = 1.6, y = 7.3, c = C.Good, tilt = -8 }, { x = 2.4, y = 6.7, c = C.Glow, tilt = 4 },
		{ x = 0.8, y = 6.2, c = C.Token, tilt = -5 }, { x = 1.9, y = 5.7, c = C.Gold, tilt = 9 },
	}
	for _, n in notes do
		local cf = Kit.at(origin, n.x, n.y, z - 0.18) * CFrame.Angles(0, 0, math.rad(n.tilt))
		Kit.block(m, Vector3.new(0.7, 0.7, 0.04), cf, n.c)
		Kit.block(m, Vector3.new(0.12, 0.12, 0.08), cf * CFrame.new(0, 0.25, -0.03), C.Danger) -- pin
	end
	return Kit.anchor(m, origin)
end
