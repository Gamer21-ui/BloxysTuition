--!strict
-- The flat's study desk (free for everyone): a desk with a drawer unit, an open notebook, a pen pot and a few books,
-- and a chair whose seat opens the study screen (attribute Study, StudyService). The wall is behind at +z; you sit
-- at -z, facing it. origin = the floor under the middle of the desk.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("HomeDesk")
	-- top, legs and a drawer unit
	Kit.block(m, Vector3.new(5.4, 0.3, 2.6), Kit.at(origin, 0, 3, 0), C.WoodLight, Enum.Material.Wood)
	for _, x in { -2.5, 2.5 } do
		Kit.block(m, Vector3.new(0.3, 2.85, 2.3), Kit.at(origin, x, 1.43, 0), C.Wood)
	end
	Kit.block(m, Vector3.new(1.6, 2.4, 2.2), Kit.at(origin, -1.5, 1.65, 0.05), C.Wood)
	for i = 0, 2 do
		Kit.block(m, Vector3.new(1.2, 0.6, 0.1), Kit.at(origin, -1.5, 0.9 + i * 0.75, -1.08), C.WoodLight)
		Kit.block(m, Vector3.new(0.4, 0.1, 0.1), Kit.at(origin, -1.5, 0.95 + i * 0.75, -1.15), C.Gold)
	end
	-- on the desk: an open notebook, a pencil, a pen pot, a stack of books
	Kit.block(m, Vector3.new(1.1, 0.06, 1.4), Kit.at(origin, 0.05, 3.18, -0.3, 8), C.White)
	Kit.block(m, Vector3.new(1.1, 0.06, 1.4), Kit.at(origin, 1.12, 3.18, -0.25, -6), C.White)
	Kit.block(m, Vector3.new(0.03, 0.08, 1.4), Kit.at(origin, 0.6, 3.21, -0.28), C.Sky)
	Kit.rod(m, 1.1, 0.08, Kit.at(origin, 0.6, 3.22, -1, 20), C.Gold)
	Kit.cylinder(m, 0.6, 0.45, Kit.at(origin, 2.2, 3.45, -0.6), C.Royal)
	for i, col in { C.Danger, C.Sky, C.Good } do
		Kit.block(m, Vector3.new(0.06, 0.6, 0.06), Kit.at(origin, 2.1 + i * 0.07, 3.85, -0.6 + (i - 2) * 0.07), col)
	end
	for i, col in { C.Sky, C.Gold, C.Token, C.Good } do
		Kit.block(m, Vector3.new(1.3, 0.28, 1), Kit.at(origin, -1.6, 3.15 + i * 0.28, 0.6, (i % 2) * 10 - 5), col)
	end
	-- chair: seat, back and legs; sitting here opens the study screen
	Kit.block(m, Vector3.new(1.8, 0.3, 1.8), Kit.at(origin, 0.3, 1.75, -2.1), C.Royal, Enum.Material.Fabric)
	Kit.block(m, Vector3.new(1.8, 2, 0.3), Kit.at(origin, 0.3, 2.9, -2.95), C.Royal, Enum.Material.Fabric)
	for _, x in { -0.45, 1.05 } do
		for _, z in { -1.4, -2.8 } do
			Kit.block(m, Vector3.new(0.2, 1.6, 0.2), Kit.at(origin, x, 0.8, z), C.Navy)
		end
	end
	local seat = Kit.seat(m, Kit.at(origin, 0.3, 1.9, -2.1, 180), 1.8, 1.8, "Study desk")
	seat:SetAttribute("Study", true)
	return Kit.anchor(m, origin)
end
