--!strict
-- Pet: Study Owl. Round navy owl with big eyes, ear tufts and a gold beak, about 2.5 studs tall. Faces -Z.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("Owl")
	Kit.ball(m, 2, Kit.at(origin, 0, 1, 0), C.Steel)
	Kit.ball(m, 1.4, Kit.at(origin, 0, 0.9, -0.35), C.Ice) -- belly
	local head = Kit.at(origin, 0, 2.1, 0)
	Kit.ball(m, 1.6, head, C.Steel)
	for _, x in { -0.38, 0.38 } do
		Kit.ball(m, 0.6, head * CFrame.new(x, 0.1, -0.55), C.White)
		Kit.ball(m, 0.3, head * CFrame.new(x, 0.1, -0.78), C.Night)
		Kit.wedge(m, Vector3.new(0.25, 0.5, 0.3), head * CFrame.new(x * 1.4, 0.85, 0), C.Navy)
		Kit.wedge(m, Vector3.new(0.2, 1.2, 0.8), Kit.at(origin, x * 2.6, 1.1, 0.1) * CFrame.Angles(math.rad(180), 0, 0), C.Navy) -- wings
		Kit.block(m, Vector3.new(0.3, 0.15, 0.4), Kit.at(origin, x * 0.8, 0.07, -0.3), C.Gold) -- feet
	end
	Kit.wedge(m, Vector3.new(0.2, 0.3, 0.25), head * CFrame.new(0, -0.2, -0.78) * CFrame.Angles(math.rad(180), 0, 0), C.Gold)
	return Kit.anchor(m, origin)
end
