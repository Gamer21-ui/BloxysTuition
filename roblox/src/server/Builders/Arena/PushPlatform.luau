--!strict
-- Arena for Push Off: a round platform in the sky made of discs stacked like a target (Config.PushOff.Rings,
-- outside in), each a little higher than the one round it so the rings read clearly. The game drops the outer
-- disc first, then the next, until only the middle is left. No rim: being pushed over the edge is the point.
-- Returns the model and the discs, outer first.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

local STEP = 0.15 -- each disc's top this much above the one round it (a step anyone walks over)

return function(origin: CFrame): (Model, { BasePart })
	local m = Kit.model("PushPlatform")
	local rings = Config.PushOff.Rings
	local colors = { C.Royal, C.Sky, C.Royal, C.Sky, C.Gold }
	local discs: { BasePart } = {}
	for i, d in rings do
		local top = (i - 1) * STEP
		local disc = Kit.cylinder(m, 2, d, Kit.at(origin, 0, top - 1, 0), colors[(i - 1) % #colors + 1])
		disc.Name = "Ring" .. i
		disc:SetAttribute("Ring", i)
		table.insert(discs, disc)
	end
	-- the underside: a stone cone of shorter discs (decoration only, under the smallest ring so it never holds anyone)
	local inner = rings[#rings]
	Kit.cylinder(m, 3, inner * 0.9, Kit.at(origin, 0, -3.6, 0), C.Stone)
	Kit.cylinder(m, 3, inner * 0.6, Kit.at(origin, 0, -6.6, 0), C.Stone)
	Kit.glow(Kit.ball(m, 3, Kit.at(origin, 0, -8.6, 0), C.Glow), C.Glow, 20)
	-- glowing dots round the outer edge (they drop with their ring)
	local outer = rings[1] / 2
	for i = 0, 23 do
		local a = math.rad(i * 15)
		local dot = Kit.block(m, Vector3.new(0.6, 0.1, 0.6), origin * CFrame.new(math.sin(a) * (outer - 1), 0.05, math.cos(a) * (outer - 1)), C.Glow)
		Kit.glow(dot, C.Glow, 0)
		dot.CanCollide = false
		dot:SetAttribute("Ring", 1)
	end
	-- the floating sign
	local sign = Kit.block(m, Vector3.new(16, 4.5, 0.6), Kit.at(origin, 0, 20, 0), C.Night)
	Kit.label(sign, "PUSH OFF", Enum.NormalId.Front, C.Gold)
	Kit.label(sign, "PUSH OFF", Enum.NormalId.Back, C.Gold)
	Kit.glow(Kit.block(m, Vector3.new(16.8, 0.5, 1), Kit.at(origin, 0, 22.5, 0), C.Sky), C.Sky, 24)
	return Kit.anchor(m, origin), discs
end
