--!strict
-- Construction site shown while an upgrade's timer runs: a ground slab, poles, planks,
-- a hazard rope and a sign. TycoonService adds the countdown label to the "Sign" part.
local Kit = require(script.Parent.Kit)
local C = Kit.C

return function(origin: CFrame, w: number, d: number, h: number): Model
	local m = Kit.model("Construction")
	local sh = math.clamp(h, 4, 24)
	Kit.block(m, Vector3.new(w, 0.3, d), Kit.at(origin, 0, 0.15, 0), C.Stone)
	-- poles every ~6 studs round the edge
	local nx = math.max(1, math.floor(w / 6))
	local nz = math.max(1, math.floor(d / 6))
	local function pole(x: number, z: number)
		Kit.block(m, Vector3.new(0.4, sh, 0.4), Kit.at(origin, x, sh / 2, z), C.Gold)
	end
	for i = 0, nx do
		local x = -w / 2 + i * w / nx
		pole(x, -d / 2)
		pole(x, d / 2)
	end
	for i = 1, nz - 1 do
		local z = -d / 2 + i * d / nz
		pole(-w / 2, z)
		pole(w / 2, z)
	end
	-- planks at each level
	for y = 4, sh, 4 do
		Kit.block(m, Vector3.new(w, 0.3, 1.2), Kit.at(origin, 0, y, -d / 2), C.WoodLight)
		Kit.block(m, Vector3.new(w, 0.3, 1.2), Kit.at(origin, 0, y, d / 2), C.WoodLight)
		Kit.block(m, Vector3.new(1.2, 0.3, d), Kit.at(origin, -w / 2, y, 0), C.WoodLight)
		Kit.block(m, Vector3.new(1.2, 0.3, d), Kit.at(origin, w / 2, y, 0), C.WoodLight)
	end
	-- low rope with hazard posts at the front
	Kit.block(m, Vector3.new(w + 2, 0.2, 0.2), Kit.at(origin, 0, 2, -d / 2 - 1), C.Gold)
	-- crates
	Kit.block(m, Vector3.new(2, 2, 2), Kit.at(origin, w / 2 - 2, 1, -d / 2 + 2, 15), C.Wood)
	Kit.block(m, Vector3.new(1.6, 1.6, 1.6), Kit.at(origin, w / 2 - 4, 0.8, -d / 2 + 2, -10), C.WoodLight)
	-- sign facing the front
	local post = Kit.block(m, Vector3.new(0.4, 5, 0.4), Kit.at(origin, -w / 2 + 2, 2.5, -d / 2 - 1.5), C.Navy)
	local sign = Kit.block(m, Vector3.new(5, 2.6, 0.3), Kit.at(origin, -w / 2 + 2, 5.5, -d / 2 - 1.5), C.Navy)
	sign.Name = "Sign"
	post.Name = "SignPost"
	return Kit.anchor(m, origin)
end
