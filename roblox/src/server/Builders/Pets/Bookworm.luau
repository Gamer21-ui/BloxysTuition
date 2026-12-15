--!strict
-- Pet: Bookworm. A green segmented worm with round glasses, about 2 studs tall. Faces -Z.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("Bookworm")
	for i = 0, 3 do
		local d = 1.3 - i * 0.15
		Kit.ball(m, d, Kit.at(origin, 0, d / 2, i * 0.9), if i % 2 == 0 then C.Leaf else C.LeafDark)
	end
	local head = Kit.at(origin, 0, 1.5, -0.6)
	Kit.ball(m, 1.5, head, C.Leaf)
	for _, x in { -0.35, 0.35 } do
		Kit.cylinder(m, 0.12, 0.55, head * CFrame.new(x, 0.15, -0.72) * CFrame.Angles(math.rad(90), 0, 0), C.Night)
		Kit.ball(m, 0.25, head * CFrame.new(x, 0.15, -0.68), C.White)
	end
	Kit.block(m, Vector3.new(0.25, 0.08, 0.08), head * CFrame.new(0, 0.15, -0.76), C.Night)
	Kit.block(m, Vector3.new(1, 0.25, 0.7), Kit.at(origin, 0, 0.12, -1.4), C.Royal) -- a little book
	return Kit.anchor(m, origin)
end
