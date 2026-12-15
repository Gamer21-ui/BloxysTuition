--!strict
-- A notice board with a little roof and pinned papers.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("NoticeBoard")
	for _, x in { -3.4, 3.4 } do
		Kit.block(m, Vector3.new(0.6, 8, 0.6), Kit.at(origin, x, 4, 0), C.Wood)
	end
	Kit.block(m, Vector3.new(6.4, 4, 0.4), Kit.at(origin, 0, 5, 0), C.Navy)
	Kit.block(m, Vector3.new(7, 0.4, 0.7), Kit.at(origin, 0, 3, 0), C.Gold)
	Kit.gableRoof(m, 7.6, 1.8, 1, Kit.at(origin, 0, 7.2, 0), C.Royal)
	local papers: { { any } } = { { -2, 5.8, C.White }, { -0.4, 4.6, C.Glow }, { 1.6, 5.6, C.Gold }, { 2.2, 4.3, C.White }, { -2.2, 4.2, C.Sky } }
	for i, p in papers do
		Kit.block(m, Vector3.new(1.3, 1.5, 0.1), Kit.at(origin, p[1], p[2], -0.27 - i * 0.04) * CFrame.Angles(0, 0, math.rad((i % 3 - 1) * 6)), p[3])
	end
	return Kit.anchor(m, origin)
end
