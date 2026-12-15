--!strict
-- A glowing board on the back wall and three rows of desks facing it.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("SmartBoard")
	local y0 = 1.2
	Kit.block(m, Vector3.new(11, 5.4, 0.4), Kit.at(origin, 0, y0 + 4.5, 8.7), C.Navy)
	local screen = Kit.glow(Kit.block(m, Vector3.new(10, 4.6, 0.2), Kit.at(origin, 0, y0 + 4.5, 8.45), C.Glow), C.Glow, 14, 0.8)
	Kit.label(screen, "y = mx + c", Enum.NormalId.Front, C.Navy)
	-- teacher's desk
	Kit.block(m, Vector3.new(5, 2.6, 2), Kit.at(origin, -5, y0 + 1.3, 5.5), C.Wood)
	-- student desks: two rows of three, leaving room by the door to walk in and gather
	for row = 0, 1 do
		for col = -1, 1 do
			local cf = Kit.at(origin, col * 6, y0, 2.2 - row * 5.2)
			Kit.block(m, Vector3.new(3.6, 0.3, 1.8), cf * CFrame.new(0, 2.6, 0), C.WoodLight)
			Kit.block(m, Vector3.new(3.2, 2.5, 0.3), cf * CFrame.new(0, 1.25, 0.6), C.Wood)
			Kit.block(m, Vector3.new(1.4, 1.6, 1.4), cf * CFrame.new(0, 0.8, -1.6), C.Royal)
			Kit.seat(m, cf * CFrame.new(0, 1.6, -1.6) * CFrame.Angles(0, math.pi, 0), 1.4, 1.4, "Chair")
		end
	end
	return Kit.anchor(m, origin)
end
