--!strict
-- Model: the owner crown (the website's owner_crown hat), built from Parts and worn on the head. A gold band of
-- 10 segments, five points with a jewel each, a velvet cushion inside. About 1.6 studs across. Faces -Z.
local Kit = require(script.Parent.Parent.Kit)

local GOLD = Color3.fromRGB(250, 204, 21)
local GOLD_DARK = Color3.fromRGB(217, 119, 6)
local VELVET = Color3.fromRGB(88, 28, 135)
local JEWELS = { Color3.fromRGB(236, 72, 153), Color3.fromRGB(59, 130, 246), Color3.fromRGB(34, 197, 94), Color3.fromRGB(168, 85, 247), Color3.fromRGB(249, 115, 22) }

-- origin: the bottom centre of the crown; width: the head's width
return function(origin: CFrame, width: number): Model
	local m = Kit.model("OwnerCrown")
	local r = width * 0.5
	local segs = 10
	local seg = 2 * math.pi * r / segs * 1.08
	for i = 0, segs - 1 do
		local a = i / segs * 2 * math.pi
		local cf = origin * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.18, -r)
		Kit.block(m, Vector3.new(seg, 0.36, 0.12), cf, GOLD, Enum.Material.Metal)
		Kit.block(m, Vector3.new(seg, 0.06, 0.16), cf * CFrame.new(0, -0.16, 0), GOLD_DARK, Enum.Material.Metal)
	end
	for i = 0, 4 do
		local a = i / 5 * 2 * math.pi
		local base = origin * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.36, -r)
		-- two ramps meeting in a peak: each rises towards the middle
		Kit.wedge(m, Vector3.new(0.1, 0.42, 0.24), base * CFrame.new(-0.12, 0.21, 0) * CFrame.Angles(0, math.rad(90), 0), GOLD, Enum.Material.Metal)
		Kit.wedge(m, Vector3.new(0.1, 0.42, 0.24), base * CFrame.new(0.12, 0.21, 0) * CFrame.Angles(0, math.rad(-90), 0), GOLD, Enum.Material.Metal)
		Kit.ball(m, 0.14, base * CFrame.new(0, 0.45, 0), GOLD, Enum.Material.Metal)
		Kit.glow(Kit.ball(m, 0.16, base * CFrame.new(0, 0, -0.07), JEWELS[i + 1], Enum.Material.Neon), JEWELS[i + 1], 4, 0.4)
	end
	Kit.cylinder(m, 0.22, r * 1.9, origin * CFrame.new(0, 0.3, 0), VELVET, Enum.Material.Fabric)
	Kit.ball(m, 0.18, origin * CFrame.new(0, 0.48, 0), GOLD, Enum.Material.Metal)
	return Kit.anchor(m, origin)
end
