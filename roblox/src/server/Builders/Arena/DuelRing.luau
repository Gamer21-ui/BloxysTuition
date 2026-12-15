--!strict
-- Arena for Duel Arena: a round platform in the sky with two podiums facing each other, a low glowing rim and a
-- floating "DUEL ARENA" sign. Returns the model and the two podium spots (facing each other).
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): (Model, { CFrame })
	local m = Kit.model("DuelRing")
	Kit.cylinder(m, 2, 44, Kit.at(origin, 0, -1, 0), C.Deep)
	Kit.cylinder(m, 3, 45.2, Kit.at(origin, 0, -3.5, 0), C.Stone) -- underside
	Kit.cylinder(m, 0.2, 18, Kit.at(origin, 0, 0.1, 0), C.Royal) -- centre disc
	for i = 0, 19 do
		local a = math.rad(i * 18)
		Kit.glow(Kit.block(m, Vector3.new(0.8, 1.2, 0.8), origin * CFrame.new(math.sin(a) * 21.4, 0.6, math.cos(a) * 21.4), C.Glow), C.Glow, 0)
	end
	local spots: { CFrame } = {}
	for i, x in { -9, 9 } do
		local base = CFrame.lookAt((origin * CFrame.new(x, 0, 0)).Position, origin.Position)
		Kit.cylinder(m, 1, 6, base * CFrame.new(0, 0.5, 0), if i == 1 then C.TeamA else C.TeamB)
		Kit.glow(Kit.cylinder(m, 0.2, 6.6, base * CFrame.new(0, 0.1, 0), C.Gold), C.Gold, 10, 0.6)
		-- a lectern in front of each podium
		Kit.block(m, Vector3.new(2.4, 3.4, 1.2), base * CFrame.new(0, 1.7, -3.6), C.Navy)
		Kit.wedge(m, Vector3.new(2.4, 0.8, 1.6), base * CFrame.new(0, 3.8, -3.6), C.WoodLight)
		table.insert(spots, base * CFrame.new(0, 1, 0))
	end
	local sign = Kit.block(m, Vector3.new(16, 4.5, 0.6), Kit.at(origin, 0, 16, 0), C.Night)
	Kit.label(sign, "DUEL ARENA", Enum.NormalId.Front, C.Gold)
	Kit.label(sign, "DUEL ARENA", Enum.NormalId.Back, C.Gold)
	Kit.glow(Kit.block(m, Vector3.new(16.8, 0.5, 1), Kit.at(origin, 0, 18.5, 0), C.Sky), C.Sky, 24)
	return Kit.anchor(m, origin), spots
end
