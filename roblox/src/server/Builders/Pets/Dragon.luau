--!strict
-- Pet: Scholar Dragon. A small royal-blue dragon with gold horns, wings, a mortarboard and a scroll. About 3.5 studs. Faces -Z.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("Dragon")
	Kit.ball(m, 2.2, Kit.at(origin, 0, 1.3, 0.3), C.Royal)
	Kit.ball(m, 1.5, Kit.at(origin, 0, 1.1, -0.2), C.Sky) -- belly
	for _, p in { { -0.7, -0.4 }, { 0.7, -0.4 }, { -0.7, 0.9 }, { 0.7, 0.9 } } do
		Kit.block(m, Vector3.new(0.5, 0.6, 0.6), Kit.at(origin, p[1], 0.3, p[2]), C.Navy)
	end
	local neck = Kit.at(origin, 0, 2.3, -0.7)
	Kit.block(m, Vector3.new(0.7, 0.9, 0.7), neck, C.Royal)
	local head = neck * CFrame.new(0, 0.7, -0.4)
	Kit.block(m, Vector3.new(1.2, 0.9, 1.3), head, C.Royal)
	Kit.block(m, Vector3.new(0.8, 0.5, 0.6), head * CFrame.new(0, -0.15, -0.9), C.Royal) -- snout
	for _, x in { -0.3, 0.3 } do
		Kit.block(m, Vector3.new(0.2, 0.25, 0.06), head * CFrame.new(x, 0.15, -0.66), C.White)
		Kit.block(m, Vector3.new(0.1, 0.15, 0.06), head * CFrame.new(x, 0.15, -0.69), C.Night)
		Kit.wedge(m, Vector3.new(0.15, 0.6, 0.35), head * CFrame.new(x * 1.3, 0.7, 0.4) * CFrame.Angles(math.rad(-25), 0, 0), C.Gold) -- horns
		Kit.wedge(m, Vector3.new(0.1, 1.4, 1.6), Kit.at(origin, x * 3.6, 2.3, 0.5) * CFrame.Angles(0, 0, math.rad(x * -60)), C.Navy) -- wings
	end
	Kit.block(m, Vector3.new(1.4, 0.1, 1.4), head * CFrame.new(0, 0.55, 0) * CFrame.Angles(0, math.rad(45), 0), C.Night) -- mortarboard
	Kit.block(m, Vector3.new(0.7, 0.3, 0.7), head * CFrame.new(0, 0.4, 0), C.Night)
	Kit.block(m, Vector3.new(0.06, 0.5, 0.06), head * CFrame.new(0.55, 0.35, -0.3), C.Gold) -- tassel
	for i = 1, 3 do
		Kit.block(m, Vector3.new(0.6 - i * 0.12, 0.5 - i * 0.08, 0.7), Kit.at(origin, 0, 1.2 - i * 0.2, 1.3 + i * 0.6), C.Royal) -- tail
	end
	Kit.rod(m, 1.2, 0.35, Kit.at(origin, 0, 0.6, -1.4), C.Ice) -- scroll
	return Kit.anchor(m, origin)
end
