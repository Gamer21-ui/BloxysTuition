--!strict
-- Arena for Quiz Battle: a round stage floating in the sky, a low glowing rim to fall over (falling off = out),
-- four lectern pillars round the edge and a big screen floating above for the questions.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame, size: number): Model
	local m = Kit.model("QuizStage")
	local r = size / 2
	Kit.cylinder(m, 2, size, Kit.at(origin, 0, -1, 0), C.Deep)
	Kit.cylinder(m, 0.2, size - 8, Kit.at(origin, 0, 0.1, 0), C.Royal) -- inner ring
	Kit.cylinder(m, 0.2, size * 0.35, Kit.at(origin, 0, 0.3, 0), C.Navy) -- centre disc
	Kit.cylinder(m, 3, size + 1.2, Kit.at(origin, 0, -3.5, 0), C.Stone) -- underside
	-- glowing rim: short posts round the edge (knee height, so you can be knocked over it)
	for i = 0, 23 do
		local a = math.rad(i * 15)
		local cf = origin * CFrame.new(math.sin(a) * (r - 0.6), 0.6, math.cos(a) * (r - 0.6))
		Kit.glow(Kit.block(m, Vector3.new(0.8, 1.2, 0.8), cf, C.Glow), C.Glow, 0)
	end
	-- four lectern pillars on the edge (cover to dodge round)
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		local cf = CFrame.lookAt((origin * CFrame.new(math.sin(a) * r * 0.55, 0, math.cos(a) * r * 0.55)).Position, origin.Position)
		Kit.block(m, Vector3.new(3, 4, 2), cf * CFrame.new(0, 2, 0), C.Navy)
		Kit.wedge(m, Vector3.new(3, 1, 2.4), cf * CFrame.new(0, 4.5, 0), C.Royal)
		Kit.glow(Kit.block(m, Vector3.new(3.2, 0.3, 0.3), cf * CFrame.new(0, 3.6, -1.1), C.Gold), C.Gold, 10)
	end
	-- the floating question screen (decoration: the questions themselves are on each player's own screen)
	local screen = Kit.block(m, Vector3.new(18, 6, 0.6), Kit.at(origin, 0, 22, 0), C.Night)
	Kit.label(screen, "QUIZ BATTLE", Enum.NormalId.Front, C.Gold)
	Kit.label(screen, "QUIZ BATTLE", Enum.NormalId.Back, C.Gold)
	Kit.glow(Kit.block(m, Vector3.new(18.8, 0.5, 1), Kit.at(origin, 0, 25.2, 0), C.Sky), C.Sky, 30)
	Kit.glow(Kit.block(m, Vector3.new(18.8, 0.5, 1), Kit.at(origin, 0, 18.8, 0), C.Sky))
	return Kit.anchor(m, origin)
end
