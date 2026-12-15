--!strict
-- Arena for Orb Rush: a walled square field with low cover blocks. Orbs are added by the game.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame, size: number): Model
	local m = Kit.model("OrbArena")
	Kit.block(m, Vector3.new(size, 2, size), Kit.at(origin, 0, -1, 0), C.Deep)
	-- grid lines
	for i = -2, 2 do
		Kit.glow(Kit.block(m, Vector3.new(size, 0.1, 0.3), Kit.at(origin, 0, 0.02, i * size / 6), C.Steel))
		Kit.glow(Kit.block(m, Vector3.new(0.3, 0.1, size), Kit.at(origin, i * size / 6, 0.02, 0), C.Steel))
	end
	-- walls (tall enough that nobody jumps out)
	local h = 14
	Kit.block(m, Vector3.new(size + 2, h, 1), Kit.at(origin, 0, h / 2, -size / 2 - 0.5), C.Navy).Transparency = 0.3
	Kit.block(m, Vector3.new(size + 2, h, 1), Kit.at(origin, 0, h / 2, size / 2 + 0.5), C.Navy).Transparency = 0.3
	Kit.block(m, Vector3.new(1, h, size + 2), Kit.at(origin, -size / 2 - 0.5, h / 2, 0), C.Navy).Transparency = 0.3
	Kit.block(m, Vector3.new(1, h, size + 2), Kit.at(origin, size / 2 + 0.5, h / 2, 0), C.Navy).Transparency = 0.3
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			Kit.glow(Kit.block(m, Vector3.new(1.4, h + 1, 1.4), Kit.at(origin, x * (size / 2 + 0.5), h / 2, z * (size / 2 + 0.5)), C.Glow), C.Glow, 24)
		end
	end
	-- cover blocks
	local rng = Random.new(3)
	for _ = 1, 8 do
		local x = rng:NextNumber(-size / 2 + 8, size / 2 - 8)
		local z = rng:NextNumber(-size / 2 + 8, size / 2 - 8)
		if math.abs(x) > 6 or math.abs(z) > 6 then
			Kit.block(m, Vector3.new(rng:NextNumber(3, 6), rng:NextNumber(2, 4), rng:NextNumber(3, 6)), Kit.at(origin, x, 1.5, z, rng:NextNumber(0, 90)), C.Royal)
		end
	end
	return Kit.anchor(m, origin)
end
