--!strict
-- Ten lamp posts lining the front path.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

local function lamp(m: Instance, cf: CFrame)
	Kit.cylinder(m, 0.6, 1.6, cf * CFrame.new(0, 0.3, 0), C.Navy)
	Kit.cylinder(m, 9, 0.5, cf * CFrame.new(0, 4.8, 0), C.Navy)
	Kit.block(m, Vector3.new(1.4, 0.3, 1.4), cf * CFrame.new(0, 9.4, 0), C.Gold)
	Kit.lamp(Kit.glow(Kit.block(m, Vector3.new(1, 1.2, 1), cf * CFrame.new(0, 10.1, 0), C.Glow), C.Glow, 16, 1.5))
	Kit.wedge(m, Vector3.new(1.4, 0.6, 0.7), cf * CFrame.new(0, 11, -0.35) * CFrame.Angles(0, math.rad(180), 0), C.Navy)
	Kit.wedge(m, Vector3.new(1.4, 0.6, 0.7), cf * CFrame.new(0, 11, 0.35), C.Navy)
end

return function(origin: CFrame): Model
	local m = Kit.model("LampPosts")
	for _, z in { -30, -15, 0, 15, 30 } do
		lamp(m, Kit.at(origin, -6, 0, z))
		lamp(m, Kit.at(origin, 6, 0, z))
	end
	return Kit.anchor(m, origin)
end
