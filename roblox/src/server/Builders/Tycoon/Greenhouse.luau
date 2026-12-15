--!strict
-- A glass greenhouse with a pitched glass roof, a dark frame and planters inside.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

local W, D, H = 16, 14, 7

return function(origin: CFrame): Model
	local m = Kit.model("Greenhouse")
	Kit.block(m, Vector3.new(W, 0.6, D), Kit.at(origin, 0, 0.3, 0), C.Stone)
	-- glass walls (door gap in the front)
	Kit.glass(m, Vector3.new(W, H, 0.3), Kit.at(origin, 0, H / 2 + 0.6, D / 2))
	Kit.glass(m, Vector3.new(0.3, H, D), Kit.at(origin, -W / 2, H / 2 + 0.6, 0))
	Kit.glass(m, Vector3.new(0.3, H, D), Kit.at(origin, W / 2, H / 2 + 0.6, 0))
	Kit.glass(m, Vector3.new(6, H, 0.3), Kit.at(origin, -5, H / 2 + 0.6, -D / 2))
	Kit.glass(m, Vector3.new(6, H, 0.3), Kit.at(origin, 5, H / 2 + 0.6, -D / 2))
	-- frame posts
	for _, x in { -W / 2, -2, 2, W / 2 } do
		for _, z in { -D / 2, D / 2 } do
			Kit.block(m, Vector3.new(0.5, H, 0.5), Kit.at(origin, x, H / 2 + 0.6, z), C.Navy)
		end
	end
	-- glass roof (ridge front-to-back) with a frame
	local roofCf = Kit.at(origin, 0, H + 0.6, 0, 90)
	for _, p in Kit.gableRoof(m, D, W, 3.5, roofCf, C.Glow):GetChildren() do
		local part = p :: BasePart
		part.Material = Enum.Material.Glass
		part.Transparency = 0.55
	end
	Kit.block(m, Vector3.new(0.5, 0.5, D + 0.4), Kit.at(origin, 0, H + 4.1, 0), C.Navy)
	-- planters
	for _, x in { -5, 5 } do
		Kit.block(m, Vector3.new(3, 1.6, 9), Kit.at(origin, x, 1.4, 1), C.Wood)
		Kit.block(m, Vector3.new(2.6, 0.2, 8.6), Kit.at(origin, x, 2.25, 1), C.LeafDark)
		for z = -2, 4, 3 do
			Kit.block(m, Vector3.new(1.4, 1.4, 1.4), Kit.at(origin, x, 3, z, 45), C.Leaf)
		end
	end
	Kit.place(m, "greenhouse", Kit.at(origin, 0, 2.5, 1))
	return Kit.anchor(m, origin)
end
