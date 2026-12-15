--!strict
-- Two rows of desks with monitors (glowing code on screen), keyboards and chairs.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

local LINES = { "print(\"hi\")", "for i = 1, 10", "x = x + 1", "if ok then", "return n * 2", "while true" }

return function(origin: CFrame): Model
	local m = Kit.model("ComputerDesks")
	local y = 1.2
	local n = 0
	for _, z in { -4, 1 } do
		Kit.block(m, Vector3.new(18, 0.4, 2.6), Kit.at(origin, 0, y + 2.8, z), C.Steel)
		for _, x in { -8.6, 8.6 } do
			Kit.block(m, Vector3.new(0.4, 2.8, 2.4), Kit.at(origin, x, y + 1.4, z), C.Navy)
		end
		for x = -6, 6, 4 do
			n += 1
			local cf = Kit.at(origin, x, y + 3, z)
			Kit.block(m, Vector3.new(0.6, 0.8, 0.4), cf * CFrame.new(0, 0.4, 0.8), C.Night)
			local screen = Kit.block(m, Vector3.new(2.6, 1.6, 0.2), cf * CFrame.new(0, 1.6, 0.9), C.Night)
			local face = Kit.glow(Kit.block(m, Vector3.new(2.3, 1.3, 0.05), cf * CFrame.new(0, 1.6, 0.78), C.Deep))
			face.Material = Enum.Material.Neon
			Kit.label(face, LINES[(n - 1) % #LINES + 1], Enum.NormalId.Front, C.Glow, Enum.Font.Code)
			Kit.block(m, Vector3.new(1.8, 0.1, 0.6), cf * CFrame.new(0, 0.05, -0.2), C.Ice)
			-- chair
			Kit.block(m, Vector3.new(1.4, 0.3, 1.4), Kit.at(origin, x, y + 1.6, z - 2.2), C.Royal)
			Kit.block(m, Vector3.new(1.4, 1.6, 0.3), Kit.at(origin, x, y + 2.5, z - 2.9), C.Royal)
			Kit.cylinder(m, 1.5, 0.3, Kit.at(origin, x, y + 0.75, z - 2.2), C.Stone)
			Kit.seat(m, Kit.at(origin, x, y + 1.75, z - 2.2, 180), 1.4, 1.4, "Chair")
			screen.Name = "Monitor"
		end
	end
	return Kit.anchor(m, origin)
end
