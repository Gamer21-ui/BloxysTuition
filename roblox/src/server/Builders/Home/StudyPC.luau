--!strict
-- A computer desk for the flat: a monitor with revision on screen, a keyboard, a mouse, a tower under the desk and
-- a gaming chair. Its seat opens the study screen too (attribute Study). Wall behind at +z; you sit at -z.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("StudyPC")
	Kit.block(m, Vector3.new(5, 0.3, 2.4), Kit.at(origin, 0, 3, 0), C.Navy)
	for _, x in { -2.3, 2.3 } do
		Kit.block(m, Vector3.new(0.3, 2.85, 2.2), Kit.at(origin, x, 1.43, 0), C.Deep)
	end
	-- monitor on a stand, its screen glowing with a page of notes
	Kit.block(m, Vector3.new(1, 0.1, 0.7), Kit.at(origin, 0, 3.2, 0.55), C.Night)
	Kit.block(m, Vector3.new(0.2, 0.9, 0.15), Kit.at(origin, 0, 3.6, 0.7), C.Night)
	Kit.block(m, Vector3.new(3.4, 2, 0.2), Kit.at(origin, 0, 4.9, 0.6), C.Night)
	Kit.glow(Kit.block(m, Vector3.new(3.1, 1.75, 0.05), Kit.at(origin, 0, 4.9, 0.48), C.Glow), C.Glow, 6, 0.6)
	for i = 0, 3 do
		Kit.block(m, Vector3.new(2.2 - (i % 2) * 0.8, 0.12, 0.03), Kit.at(origin, -0.3 - (i % 2) * 0.4, 5.4 - i * 0.35, 0.44), C.Navy)
	end
	-- keyboard and mouse
	Kit.block(m, Vector3.new(2.2, 0.1, 0.7), Kit.at(origin, -0.2, 3.2, -0.35), C.Steel)
	Kit.block(m, Vector3.new(0.3, 0.1, 0.45), Kit.at(origin, 1.4, 3.2, -0.35), C.Steel)
	-- tower under the desk, with a light strip
	Kit.block(m, Vector3.new(0.9, 2, 2), Kit.at(origin, 1.6, 1, 0.1), C.Night)
	Kit.glow(Kit.block(m, Vector3.new(0.05, 1.6, 0.1), Kit.at(origin, 1.13, 1.1, -0.7), C.Token))
	-- the chair
	Kit.block(m, Vector3.new(1.9, 0.35, 1.9), Kit.at(origin, 0, 1.75, -2.1), C.Danger, Enum.Material.Fabric)
	Kit.block(m, Vector3.new(1.9, 2.6, 0.35), Kit.at(origin, 0, 3.2, -3), C.Danger, Enum.Material.Fabric)
	Kit.block(m, Vector3.new(1.2, 0.5, 0.36), Kit.at(origin, 0, 4.1, -3.01), C.Night)
	Kit.cylinder(m, 1.2, 0.3, Kit.at(origin, 0, 1, -2.1), C.Night)
	Kit.block(m, Vector3.new(1.8, 0.2, 0.3), Kit.at(origin, 0, 0.35, -2.1), C.Night)
	Kit.block(m, Vector3.new(0.3, 0.2, 1.8), Kit.at(origin, 0, 0.35, -2.1), C.Night)
	local seat = Kit.seat(m, Kit.at(origin, 0, 1.92, -2.1, 180), 1.9, 1.9, "Study PC")
	seat:SetAttribute("Study", true)
	return Kit.anchor(m, origin)
end
