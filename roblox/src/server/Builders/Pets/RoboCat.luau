--!strict
-- Pet: Robo-Cat. Blocky steel cat with glowing eyes and an antenna, about 2.5 studs tall. Faces -Z.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("RoboCat")
	Kit.block(m, Vector3.new(1.4, 1.1, 2.2), Kit.at(origin, 0, 1.05, 0.2), C.Steel, Enum.Material.Metal)
	for _, p in { { -0.5, -0.6 }, { 0.5, -0.6 }, { -0.5, 0.9 }, { 0.5, 0.9 } } do
		Kit.block(m, Vector3.new(0.35, 0.5, 0.35), Kit.at(origin, p[1], 0.25, p[2]), C.Navy)
	end
	local head = Kit.at(origin, 0, 1.9, -0.9)
	Kit.block(m, Vector3.new(1.4, 1.1, 1.1), head, C.Steel, Enum.Material.Metal)
	Kit.block(m, Vector3.new(1.1, 0.6, 0.05), head * CFrame.new(0, 0, -0.56), C.Night)
	for _, x in { -0.25, 0.25 } do
		Kit.glow(Kit.block(m, Vector3.new(0.22, 0.22, 0.06), head * CFrame.new(x, 0.05, -0.6), C.Glow), C.Glow, 4, 1)
		Kit.wedge(m, Vector3.new(0.35, 0.45, 0.35), head * CFrame.new(x * 2, 0.77, 0), C.Steel)
	end
	Kit.block(m, Vector3.new(0.1, 0.6, 0.1), head * CFrame.new(0, 0.85, 0.2), C.Stone)
	Kit.glow(Kit.ball(m, 0.25, head * CFrame.new(0, 1.2, 0.2), C.Gold), C.Gold, 3, 1)
	Kit.block(m, Vector3.new(0.2, 0.2, 1.2), Kit.at(origin, 0, 1.6, 1.4) * CFrame.Angles(math.rad(-40), 0, 0), C.Navy) -- tail
	return Kit.anchor(m, origin)
end
