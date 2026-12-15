--!strict
-- Walls for the school buildings: four walls with a doorway at the front (-z, facing the hub),
-- window panes and a trim band. Used by several builders so the campus looks consistent.
local Kit = require(script.Parent.Kit)
local C = Kit.C

export type Options = {
	wall: Color3?,
	trim: Color3?,
	windows: number?, -- windows per side wall
	glassFront: boolean?, -- whole front is glass with a doorway between the middle posts (tech block)
	doorWidth: number?,
	doorHeight: number?,
	thickness: number?,
}

local function windowRow(m: Instance, origin: CFrame, length: number, count: number, y: number, along: string, offset: number, h: number)
	if count <= 0 then
		return
	end
	local gap = length / (count + 1)
	for i = 1, count do
		local p = -length / 2 + gap * i
		local cf = if along == "x"
			then Kit.at(origin, p, y, offset)
			else Kit.at(origin, offset, y, p, 90)
		Kit.glass(m, Vector3.new(3, h * 0.35, 1.2), cf)
		Kit.block(m, Vector3.new(3.8, 0.5, 1.4), cf * CFrame.new(0, -h * 0.175 - 0.25, 0), C.Ice)
	end
end

return function(parent: Instance, origin: CFrame, w: number, d: number, h: number, opts: Options?): Model
	local o: Options = opts or {}
	local t = o.thickness or 1
	local wall = o.wall or C.Deep
	local trim = o.trim or C.Gold
	local dw = o.doorWidth or 6
	local dh = math.min(o.doorHeight or 8, h - 2)
	local m = Kit.model("Walls", parent)

	-- back and sides
	Kit.block(m, Vector3.new(w, h, t), Kit.at(origin, 0, h / 2, d / 2 - t / 2), wall)
	Kit.block(m, Vector3.new(t, h, d), Kit.at(origin, -w / 2 + t / 2, h / 2, 0), wall)
	Kit.block(m, Vector3.new(t, h, d), Kit.at(origin, w / 2 - t / 2, h / 2, 0), wall)

	-- front with a doorway
	local fz = -d / 2 + t / 2
	if o.glassFront then
		-- frame: posts and a top beam that stand a little proud of the glass and sit INSIDE the side walls,
		-- so no frame face lies in the same plane as a wall face (that flickers)
		local inner = w / 2 - t -- inside face of the side walls
		-- glass either side of the doorway (the gap between the two middle posts) and a pane above it;
		-- every pane's ends are hidden in a post
		local pane = inner - 0.2 - w / 6
		for _, sx in { -1, 1 } do
			Kit.glass(m, Vector3.new(pane, h - 2, t * 0.6), Kit.at(origin, sx * (w / 6 + pane / 2), h / 2 + 0.5, fz))
		end
		Kit.glass(m, Vector3.new(w / 3, h - 0.9 - dh, t * 0.6), Kit.at(origin, 0, (dh + 0.4 + h - 0.5) / 2, fz))
		Kit.block(m, Vector3.new(w / 3 - 0.2, 0.8, t + 0.2), Kit.at(origin, 0, dh + 0.2, fz), C.Navy) -- door head
		for _, x in { -inner + 0.5, -w / 6, w / 6, inner - 0.5 } do
			Kit.block(m, Vector3.new(1, h - 0.1, t + 0.3), Kit.at(origin, x, (h - 0.1) / 2, fz), C.Navy)
		end
		Kit.block(m, Vector3.new(w - 2 * t, 1, t + 0.4), Kit.at(origin, 0, h - 0.6, fz), C.Navy)
	else
		local side = (w - dw) / 2
		Kit.block(m, Vector3.new(side, h, t), Kit.at(origin, -(dw / 2 + side / 2), h / 2, fz), wall)
		Kit.block(m, Vector3.new(side, h, t), Kit.at(origin, dw / 2 + side / 2, h / 2, fz), wall)
		Kit.block(m, Vector3.new(dw, h - dh, t), Kit.at(origin, 0, dh + (h - dh) / 2, fz), wall)
		-- door frame: posts reach 0.1 into the doorway and the lintel 0.1 below the wall above it, so their
		-- faces never share a plane with the wall's (coplanar faces flicker)
		Kit.block(m, Vector3.new(dw + 1, 0.9, t + 0.4), Kit.at(origin, 0, dh + 0.35, fz), trim)
		Kit.block(m, Vector3.new(0.7, dh - 0.1, t + 0.4), Kit.at(origin, -dw / 2 - 0.25, (dh - 0.1) / 2 + 0.05, fz), trim)
		Kit.block(m, Vector3.new(0.7, dh - 0.1, t + 0.4), Kit.at(origin, dw / 2 + 0.25, (dh - 0.1) / 2 + 0.05, fz), trim)
	end

	-- trim band round the top
	Kit.block(m, Vector3.new(w + 0.6, 0.8, 0.6), Kit.at(origin, 0, h - 0.4, -d / 2 - 0.2), trim)
	Kit.block(m, Vector3.new(w + 0.6, 0.8, 0.6), Kit.at(origin, 0, h - 0.4, d / 2 + 0.2), trim)
	Kit.block(m, Vector3.new(0.6, 0.8, d + 0.6), Kit.at(origin, -w / 2 - 0.2, h - 0.4, 0), trim)
	Kit.block(m, Vector3.new(0.6, 0.8, d + 0.6), Kit.at(origin, w / 2 + 0.2, h - 0.4, 0), trim)

	-- windows on the sides and back
	local n = o.windows or 2
	local wy = h * 0.55
	windowRow(m, origin, d - 4, n, wy, "z", -w / 2 + t / 2, h)
	windowRow(m, origin, d - 4, n, wy, "z", w / 2 - t / 2, h)
	windowRow(m, origin, w - 4, n + 1, wy, "x", d / 2 - t / 2, h)
	if not o.glassFront then
		-- front windows either side of the door
		local fx = dw / 2 + (w / 2 - dw / 2) / 2
		Kit.glass(m, Vector3.new(3, h * 0.35, 1.2), Kit.at(origin, -fx, wy, fz))
		Kit.glass(m, Vector3.new(3, h * 0.35, 1.2), Kit.at(origin, fx, wy, fz))
	end
	return m
end
