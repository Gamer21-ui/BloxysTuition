--!strict
-- Hedges, round shrubs and benches in a ring round the courtyard fountain, open at the front and back.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("Garden")
	-- lawn ring
	for i = 0, 15 do
		local deg = i * 22.5
		if not (deg > 150 and deg < 210) and not (deg < 30 or deg > 330) then
			local cf = origin * CFrame.Angles(0, math.rad(deg), 0)
			Kit.block(m, Vector3.new(4.4, 0.3, 4), cf * CFrame.new(0, 0.15, -11), C.Grass)
			Kit.block(m, Vector3.new(4.2, 2, 1.4), cf * CFrame.new(0, 1.2, -12.8), C.LeafDark)
		end
	end
	-- low round shrubs in pots on the diagonals (small, so the courtyard stays open)
	for _, deg in { 45, 135, 225, 315 } do
		local cf = origin * CFrame.Angles(0, math.rad(deg), 0) * CFrame.new(0, 0, -12)
		Kit.cylinder(m, 1, 2.2, cf * CFrame.new(0, 0.5, 0), C.Stone)
		Kit.ball(m, 2.6, cf * CFrame.new(0, 2.1, 0), C.Leaf)
		Kit.ball(m, 1.6, cf * CFrame.new(0.5, 3.1, 0.3), C.LeafDark)
	end
	-- benches facing the fountain
	for _, deg in { 90, 270 } do
		local cf = origin * CFrame.Angles(0, math.rad(deg), 0) * CFrame.new(0, 0, -9)
		Kit.block(m, Vector3.new(5, 0.4, 1.6), cf * CFrame.new(0, 1.6, 0), C.WoodLight)
		Kit.block(m, Vector3.new(5, 1.4, 0.3), cf * CFrame.new(0, 2.4, -0.8), C.WoodLight)
		for _, sx in { -1.2, 1.2 } do -- two places, facing the fountain
			Kit.seat(m, cf * CFrame.new(sx, 1.8, 0) * CFrame.Angles(0, math.pi, 0), 1.6, 1.4, "Bench")
		end
		for _, x in { -2, 2 } do
			Kit.block(m, Vector3.new(0.4, 1.4, 1.4), cf * CFrame.new(x, 0.7, 0), C.Navy)
		end
	end
	-- flower dots
	local rng = Random.new(7)
	for _ = 1, 24 do
		local deg = rng:NextNumber(35, 145) + (if rng:NextNumber() < 0.5 then 180 else 0)
		local cf = origin * CFrame.Angles(0, math.rad(deg), 0) * CFrame.new(0, 0.5, -rng:NextNumber(10, 11.8))
		Kit.block(m, Vector3.new(0.5, 0.5, 0.5), cf, if rng:NextNumber() < 0.5 then C.Gold else C.Token)
	end
	return Kit.anchor(m, origin)
end
