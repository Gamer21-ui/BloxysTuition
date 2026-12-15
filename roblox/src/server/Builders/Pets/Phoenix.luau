--!strict
-- Pet: Phoenix. A gold-and-orange bird with glowing wings and tail feathers, hovers about 3 studs up. Faces -Z.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

local FLAME = Color3.fromRGB(255, 140, 40)

return function(origin: CFrame): Model
	local m = Kit.model("Phoenix")
	local body = Kit.at(origin, 0, 1.4, 0)
	Kit.ball(m, 1.4, body, C.Gold, Enum.Material.Neon)
	local head = body * CFrame.new(0, 0.8, -0.6)
	Kit.ball(m, 0.9, head, FLAME)
	Kit.wedge(m, Vector3.new(0.15, 0.25, 0.4), head * CFrame.new(0, -0.05, -0.55) * CFrame.Angles(math.rad(180), 0, 0), C.Gold)
	for _, x in { -0.2, 0.2 } do
		Kit.ball(m, 0.18, head * CFrame.new(x, 0.1, -0.4), C.Night)
	end
	Kit.wedge(m, Vector3.new(0.1, 0.5, 0.4), head * CFrame.new(0, 0.55, 0.1), FLAME) -- crest
	for _, x in { -1, 1 } do
		for i = 0, 2 do
			local col = if i == 1 then C.Gold else FLAME
			Kit.glow(Kit.wedge(m, Vector3.new(0.1, 0.5 + i * 0.15, 1.2 - i * 0.2),
				body * CFrame.new(x * (0.9 + i * 0.5), 0.3 + i * 0.15, 0.1 + i * 0.15) * CFrame.Angles(0, 0, math.rad(x * 70)),
				col), col, if i == 0 then 6 else nil, 0.6)
		end
	end
	for i = -1, 1 do
		Kit.wedge(m, Vector3.new(0.1, 0.3, 1.4), body * CFrame.new(i * 0.25, -0.3, 1.1) * CFrame.Angles(math.rad(-20), math.rad(i * 15), 0), FLAME, Enum.Material.Neon)
	end
	m:SetAttribute("Hover", true)
	return Kit.anchor(m, origin)
end
