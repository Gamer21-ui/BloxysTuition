--!strict
-- Arena for Falling Tiles: a grid of floating tiles over a glowing void, with a rim to watch from.
-- Returns the model and the list of tiles (row by row).
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame, cols: number, rows: number, tileSize: number): (Model, { BasePart })
	local m = Kit.model("TileArena")
	local tiles: { BasePart } = {}
	local w = cols * tileSize
	local d = rows * tileSize
	for r = 0, rows - 1 do
		for c = 0, cols - 1 do
			local x = -w / 2 + tileSize / 2 + c * tileSize
			local z = -d / 2 + tileSize / 2 + r * tileSize
			local color = if (r + c) % 2 == 0 then C.Royal else C.Deep
			local t = Kit.block(m, Vector3.new(tileSize - 0.3, 1, tileSize - 0.3), Kit.at(origin, x, 0, z), color)
			t.Name = "Tile"
			table.insert(tiles, t)
		end
	end
	-- glowing void far below so falling looks like falling
	local void = Kit.glow(Kit.block(m, Vector3.new(w + 60, 1, d + 60), Kit.at(origin, 0, -60, 0), C.Navy))
	void.Transparency = 0.2
	void.CanCollide = false
	-- corner pylons
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local cf = Kit.at(origin, sx * (w / 2 + 4), -4, sz * (d / 2 + 4))
			Kit.block(m, Vector3.new(3, 20, 3), cf, C.Navy)
			Kit.glow(Kit.ball(m, 2.4, cf * CFrame.new(0, 11, 0), C.Glow), C.Glow, 30, 2)
		end
	end
	return Kit.anchor(m, origin), tiles
end
