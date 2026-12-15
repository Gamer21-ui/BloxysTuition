--!strict
-- Four house banners on tall poles round the courtyard. Each flag hangs from an arm beside its pole (on the
-- outer side), so the pole never crosses the house name.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

local HOUSES: { { any } } = { { "Sky", C.Sky }, { "Gold", C.Gold }, { "Violet", C.Token }, { "Glow", C.Glow } }

return function(origin: CFrame): Model
	local m = Kit.model("Banners")
	local spots = { { -14, -12 }, { 14, -12 }, { -14, 13 }, { 14, 13 } }
	for i, s in spots do
		local cf = Kit.at(origin, s[1], 0, s[2])
		Kit.block(m, Vector3.new(2, 0.6, 2), cf * CFrame.new(0, 0.3, 0), C.Stone)
		Kit.cylinder(m, 15, 0.5, cf * CFrame.new(0, 7.8, 0), C.Navy)
		Kit.lamp(Kit.glow(Kit.ball(m, 0.9, cf * CFrame.new(0, 15.6, 0), C.Gold)))
		local out = if s[1] < 0 then -1 else 1
		local fx = out * 2.1 -- flag centre: clear of the pole (radius 0.25)
		Kit.block(m, Vector3.new(4, 0.3, 0.3), cf * CFrame.new(out * 1.9, 14.4, 0), C.Gold) -- arm
		local flag = Kit.block(m, Vector3.new(3, 6, 0.15), cf * CFrame.new(fx, 11.2, 0), HOUSES[i][2])
		Kit.block(m, Vector3.new(3.2, 0.4, 0.3), cf * CFrame.new(fx, 8, 0), C.Gold)
		Kit.label(flag, HOUSES[i][1], Enum.NormalId.Front, C.Night)
		Kit.label(flag, HOUSES[i][1], Enum.NormalId.Back, C.Night)
	end
	return Kit.anchor(m, origin)
end
