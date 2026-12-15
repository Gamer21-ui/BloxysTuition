--!strict
-- Arena for Obby of Knowledge: a course in the sky along +Z, 24 studs wide so a full match fits. Sections of
-- stepping stones, beams with hurdles and rising stairs, each ending at a gate: a wall you pass by answering a
-- question (the game teleports you through). Then the finish pad. Falling = back to your last gate.
-- Returns the model and where things are: the start, each gate (the zone in front of it and where passing puts
-- you) and the finish zone.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

export type Gate = { zone: CFrame, zoneSize: Vector3, pass: CFrame }
export type Layout = { start: CFrame, gates: { Gate }, finish: CFrame, finishSize: Vector3 }

local W = 24 -- course width

return function(origin: CFrame, sections: number): (Model, Layout)
	local m = Kit.model("ObbyCourse")
	-- a pad whose top is at height y, centred on x, z
	local function pad(x: number, y: number, z: number, sx: number, sz: number, color: Color3): Part
		return Kit.block(m, Vector3.new(sx, 1, sz), Kit.at(origin, x, y - 0.5, z), color)
	end
	local layout: Layout = { start = Kit.at(origin, 0, 3, 5), gates = {}, finish = origin, finishSize = Vector3.zero }

	pad(0, 0, 8, W, 16, C.Navy) -- start: z 0..16
	local start = Kit.block(m, Vector3.new(14, 3, 0.4), Kit.at(origin, 0, 6, 0.4), C.Night)
	Kit.label(start, "OBBY OF KNOWLEDGE", Enum.NormalId.Back, C.Gold)
	local z, y = 16, 0

	local function stones(rows: number)
		for r = 1, rows do
			local cz = z + 7 + (r - 1) * 10
			local xs = if r % 2 == 1 then { -8, 0, 8 } else { -4, 4 }
			for _, x in xs do
				pad(x, y, cz, 6, 6, if (r + x) % 2 == 0 then C.Sky else C.Glow)
			end
		end
		z += 4 + rows * 10
	end

	for s = 1, sections do
		local kind = (s - 1) % 3
		if kind == 0 then
			stones(4)
		elseif kind == 1 then
			-- three beams with two hurdles each
			for _, x in { -8, 0, 8 } do
				pad(x, y, z + 18, 3, 30, C.WoodLight)
				for _, hz in { 12, 24 } do
					Kit.block(m, Vector3.new(3, 1.4, 0.8), Kit.at(origin, x, y + 0.7, z + hz), C.Danger)
				end
			end
			z += 36
		else
			-- five steps up, two studs each, with gaps
			for k = 1, 5 do
				pad(0, y + 2 * k, z + 3 + (k - 1) * 8 + 2.5, W - 4, 5, if k % 2 == 0 then C.Steel else C.Royal)
			end
			y += 10
			z += 43
		end
		-- the gate: a wall across the course (wider than it, so nobody jumps round it) with a glowing panel
		pad(0, y, z + 10, W, 20, C.Navy)
		Kit.block(m, Vector3.new(W + 8, 12, 1), Kit.at(origin, 0, y + 6, z + 10), C.Night)
		for _, x in { -(W / 2 + 4), W / 2 + 4 } do
			Kit.block(m, Vector3.new(2, 14, 2), Kit.at(origin, x, y + 7, z + 10), C.Gold)
		end
		Kit.block(m, Vector3.new(W + 10, 1.2, 2), Kit.at(origin, 0, y + 14.6, z + 10), C.Gold)
		local panel = Kit.glow(Kit.block(m, Vector3.new(W - 6, 7, 0.2), Kit.at(origin, 0, y + 6, z + 9.4), C.Deep), C.Glow, 12, 0.6)
		Kit.label(panel, "GATE " .. s .. "\nANSWER TO PASS", Enum.NormalId.Front, C.Gold)
		table.insert(layout.gates, {
			zone = Kit.at(origin, 0, y + 3, z + 5),
			zoneSize = Vector3.new(W, 8, 9),
			pass = Kit.at(origin, 0, y + 3, z + 15),
		})
		z += 20
	end

	-- last stretch and the finish
	stones(2)
	pad(0, y, z + 8, W, 16, C.Gold)
	Kit.glow(Kit.cylinder(m, 0.2, 10, Kit.at(origin, 0, y + 0.1, z + 8), C.White), C.Gold, 16)
	local arch = Kit.block(m, Vector3.new(W, 2, 1), Kit.at(origin, 0, y + 11, z + 15), C.Gold)
	Kit.label(arch, "FINISH", Enum.NormalId.Front, C.Navy)
	for _, x in { -(W / 2 - 1), W / 2 - 1 } do
		Kit.block(m, Vector3.new(1.5, 10, 1.5), Kit.at(origin, x, y + 5, z + 15), C.Gold)
	end
	layout.finish = Kit.at(origin, 0, y + 3, z + 8)
	layout.finishSize = Vector3.new(W, 8, 16)
	return Kit.anchor(m, origin), layout
end
