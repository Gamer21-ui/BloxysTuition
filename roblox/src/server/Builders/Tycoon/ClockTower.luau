--!strict
-- A tall clock tower: stone base, tapering shaft, four glowing clock faces, a belfry and a spire.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("ClockTower")
	Kit.block(m, Vector3.new(10, 2, 10), Kit.at(origin, 0, 1, 0), C.Stone)
	Kit.block(m, Vector3.new(8, 24, 8), Kit.at(origin, 0, 14, 0), C.Deep)
	-- corner pilasters
	for _, x in { -4, 4 } do
		for _, z in { -4, 4 } do
			Kit.block(m, Vector3.new(1, 24, 1), Kit.at(origin, x, 14, z), C.Royal)
		end
	end
	Kit.block(m, Vector3.new(9, 1, 9), Kit.at(origin, 0, 26.5, 0), C.Gold)
	-- clock section with faces on all four sides
	Kit.block(m, Vector3.new(8, 8, 8), Kit.at(origin, 0, 31, 0), C.Navy)
	local clock = Kit.model("Clock", m)
	for i = 0, 3 do
		local face = origin * CFrame.new(0, 31, 0) * CFrame.Angles(0, math.rad(i * 90), 0) * CFrame.new(0, 0, -4.1)
		local disc = Kit.glow(Kit.rod(m, 0.3, 6.4, face * CFrame.Angles(0, math.rad(90), 0), C.Ice), C.White, 0)
		disc.Material = Enum.Material.Neon
		Kit.rod(m, 0.25, 7, face * CFrame.new(0, 0, 0.05) * CFrame.Angles(0, math.rad(90), 0), C.Gold)
		-- hands (turned by TycoonService's clock script)
		local hour = Kit.block(clock, Vector3.new(0.35, 2, 0.15), face * CFrame.new(0, 0.8, -0.25), C.Night)
		local minute = Kit.block(clock, Vector3.new(0.25, 2.8, 0.15), face * CFrame.new(0, 1.2, -0.3), C.Night)
		hour.Name = "Hour"
		minute.Name = "Minute"
		hour:SetAttribute("Pivot", face.Position)
		minute:SetAttribute("Pivot", face.Position)
		hour:SetAttribute("Face", i)
		minute:SetAttribute("Face", i)
	end
	-- belfry with arches
	Kit.block(m, Vector3.new(8.6, 0.6, 8.6), Kit.at(origin, 0, 35.3, 0), C.Gold)
	for _, x in { -3.6, 3.6 } do
		for _, z in { -3.6, 3.6 } do
			Kit.block(m, Vector3.new(1, 5, 1), Kit.at(origin, x, 38, z), C.Deep)
		end
	end
	Kit.cylinder(m, 2.4, 3, Kit.at(origin, 0, 37.5, 0), C.Gold)
	Kit.block(m, Vector3.new(8.6, 0.8, 8.6), Kit.at(origin, 0, 40.8, 0), C.Royal)
	-- spire: four wedges, tall sides in the middle, sloping down to each edge
	local spire = Kit.at(origin, 0, 41.2, 0)
	for i = 0, 3 do
		Kit.wedge(m, Vector3.new(8.6, 8, 4.3), spire * CFrame.Angles(0, math.rad(i * 90), 0) * CFrame.new(0, 4, -2.15), C.Royal)
	end
	Kit.cylinder(m, 3, 0.3, Kit.at(origin, 0, 50.7, 0), C.Gold)
	Kit.glow(Kit.ball(m, 0.9, Kit.at(origin, 0, 52.4, 0), C.Gold), C.Gold, 20)
	return Kit.anchor(m, origin)
end
