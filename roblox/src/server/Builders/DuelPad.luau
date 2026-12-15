--!strict
-- Model: the 1v1 pad in the hub. A round stage 14 studs across with two standing circles (gold and sky, one per
-- duellist), a line between them, and an arch behind with the "1v1 DUEL" sign and two lanterns. Faces -Z (the
-- arch is at +Z). The part named "Pad" is the stage top; standing on it counts (DuelPadService).
local Kit = require(script.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("DuelPad")
	Kit.cylinder(m, 0.3, 15, Kit.at(origin, 0, 0.65, 0), C.Navy)
	local pad = Kit.cylinder(m, 0.3, 13.6, Kit.at(origin, 0, 0.95, 0), C.Deep)
	pad.Name = "Pad"
	for i, x in { -3.4, 3.4 } do
		local color = if i == 1 then C.Gold else C.Sky
		Kit.glow(Kit.cylinder(m, 0.12, 4.8, Kit.at(origin, x, 1.16, 0), color), color, 10, 0.8)
		Kit.cylinder(m, 0.14, 3.8, Kit.at(origin, x, 1.2, 0), C.Navy)
	end
	Kit.glow(Kit.block(m, Vector3.new(0.3, 0.12, 6), Kit.at(origin, 0, 1.16, 0), C.White))
	-- the arch
	for _, x in { -6, 6 } do
		Kit.block(m, Vector3.new(0.9, 9, 0.9), Kit.at(origin, x, 5.3, 6.2), C.Navy)
		Kit.block(m, Vector3.new(1.3, 0.4, 1.3), Kit.at(origin, x, 1, 6.2), C.Stone)
		local lantern = Kit.block(m, Vector3.new(0.8, 1, 0.8), Kit.at(origin, x, 10.3, 6.2), C.Gold)
		Kit.lamp(Kit.glow(lantern, C.Gold, 14, 1), 0)
	end
	local sign = Kit.block(m, Vector3.new(13, 2.6, 0.5), Kit.at(origin, 0, 8.6, 6.2), C.Navy)
	sign.Name = "Sign"
	Kit.label(sign, "1v1 DUEL", Enum.NormalId.Front, C.Gold)
	Kit.glow(Kit.block(m, Vector3.new(13.4, 0.2, 0.6), Kit.at(origin, 0, 7.2, 6.2), C.Glow))
	Kit.glow(Kit.block(m, Vector3.new(13.4, 0.2, 0.6), Kit.at(origin, 0, 10, 6.2), C.Glow))
	return Kit.anchor(m, origin)
end
