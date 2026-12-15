--!strict
-- Two lab benches with sinks, taps, flasks and Bunsen burners.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("LabBenches")
	local y = 1.2
	for _, z in { -3, 3 } do
		local cf = Kit.at(origin, 0, y, z)
		Kit.block(m, Vector3.new(16, 3, 3), cf * CFrame.new(0, 1.5, 0), C.Navy)
		Kit.block(m, Vector3.new(16.4, 0.3, 3.4), cf * CFrame.new(0, 3.15, 0), C.Ice)
		-- sink + tap
		Kit.block(m, Vector3.new(2, 0.1, 1.6), cf * CFrame.new(-5, 3.3, 0), C.Stone)
		Kit.block(m, Vector3.new(0.2, 1.4, 0.2), cf * CFrame.new(-5, 4, 1), C.Gold)
		Kit.block(m, Vector3.new(0.2, 0.2, 0.8), cf * CFrame.new(-5, 4.6, 0.7), C.Gold)
		-- flasks
		for i, col in { C.Good, C.Token, C.Glow } do
			local fx = -1 + i * 1.6
			Kit.glow(Kit.ball(m, 0.9, cf * CFrame.new(fx, 3.75, -0.4), col))
			Kit.cylinder(m, 0.6, 0.3, cf * CFrame.new(fx, 4.4, -0.4), C.Ice).Transparency = 0.3
		end
		-- Bunsen burner
		Kit.cylinder(m, 0.2, 0.8, cf * CFrame.new(5, 3.4, 0), C.Stone)
		Kit.cylinder(m, 1, 0.3, cf * CFrame.new(5, 3.9, 0), C.Stone)
		local flame = Kit.glow(Kit.ball(m, 0.5, cf * CFrame.new(5, 4.6, 0), C.Sky), C.Sky, 6)
		flame.CanCollide = false
		-- stools
		for _, sx in { -4, 0, 4 } do
			Kit.cylinder(m, 2.2, 0.3, cf * CFrame.new(sx, 1.1, -z / math.abs(z) * 2.2), C.Stone)
			Kit.cylinder(m, 0.3, 1.2, cf * CFrame.new(sx, 2.3, -z / math.abs(z) * 2.2), C.Royal)
			Kit.seat(m, cf * CFrame.new(sx, 2.45, -z / math.abs(z) * 2.2) * CFrame.Angles(0, if z < 0 then 0 else math.pi, 0), 1.2, 1.2, "Stool")
		end
	end
	return Kit.anchor(m, origin)
end
