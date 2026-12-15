--!strict
-- Falling Tiles: everyone stands on a grid of tiles; tiles flash and drop, faster and faster.
-- Last one standing wins (team mode: last team with someone standing). Works for 1v1, team and ffa.
local ServerScriptService = game:GetService("ServerScriptService")

local Common = require(script.Parent.Common)
local TileFloor = require(ServerScriptService.Server.Builders.Arena.TileFloor)
local Theme = require(game:GetService("ReplicatedStorage").Shared.Theme)

local COLS, ROWS, TILE = 9, 9, 8
local MAX_SECONDS = 150

local Game: Common.Game = {
	name = "FallingTiles",
	label = "Falling Tiles",
	blurb = "Tiles drop away. Keep moving. Last one standing wins.",
	modes = { ["1v1"] = true, team = true, ffa = true },
	run = function(ctx: Common.Context): { { number } }
		local arena, tiles = TileFloor(ctx.origin, COLS, ROWS, TILE)
		arena.Parent = workspace
		local alive: { [Player]: boolean } = {}
		local outOrder: { { number } } = {} -- groups, first out first

		-- spawn everyone on the middle ring of tiles
		local spawns = Common.ring(ctx.origin * CFrame.new(0, 1, 0), #ctx.players, 18)
		for i, p in ctx.players do
			Common.teleport(p, spawns[i])
			Common.freeze(p, true)
			Common.outline(p, ctx.teams and ctx.teams[p.UserId] or nil)
			alive[p] = true
		end
		for n = 3, 1, -1 do
			ctx.status(tostring(n))
			task.wait(1)
		end
		ctx.status("Go! Keep moving!")
		for _, p in ctx.players do
			Common.freeze(p, false)
		end

		local function sidesLeft(): number
			if ctx.teams then
				local seen: { [number]: boolean } = {}
				local n = 0
				for p in alive do
					local t = ctx.teams[p.UserId]
					if t and not seen[t] then
						seen[t] = true
						n += 1
					end
				end
				return n
			end
			local n = 0
			for _ in alive do
				n += 1
			end
			return n
		end

		local remaining = table.clone(tiles)
		local started = os.clock()
		local nextDrop = 0
		while sidesLeft() > 1 and os.clock() - started < MAX_SECONDS do
			local t = os.clock() - started
			-- drop tiles: one every 0.7s at the start, down to several a second
			if os.clock() >= nextDrop and #remaining > 0 then
				local batch = 1 + math.floor(t / 30)
				for _ = 1, batch do
					if #remaining == 0 then
						break
					end
					local tile = table.remove(remaining, math.random(1, #remaining)) :: BasePart
					tile.Color = Theme.Color.Danger
					tile.Material = Enum.Material.Neon
					task.delay(0.9, function()
						if tile.Parent then
							tile.Anchored = false
							tile.CanCollide = false
							task.delay(2, function()
								tile:Destroy()
							end)
						end
					end)
				end
				nextDrop = os.clock() + math.max(0.15, 0.7 - t / 120)
			end
			-- who fell?
			local fell = {}
			for p in alive do
				local root = Common.root(p)
				if not Common.alive(p) or not root or root.Position.Y < ctx.origin.Y - 12 then
					table.insert(fell, p)
				end
			end
			if #fell > 0 then
				local group = {}
				for _, p in fell do
					alive[p] = nil
					table.insert(group, p.UserId)
					ctx.out(p)
				end
				table.insert(outOrder, group)
			end
			task.wait(0.1)
		end

		-- ranking: survivors first, then the last ones out
		local ranking: { { number } } = {}
		if ctx.teams then
			local winners, losers = {}, {}
			local winTeam: number? = nil
			for p in alive do
				winTeam = ctx.teams[p.UserId]
			end
			if winTeam and sidesLeft() == 1 then
				for _, p in ctx.players do
					table.insert(if ctx.teams[p.UserId] == winTeam then winners else losers, p.UserId)
				end
				ranking = { winners, losers }
			else
				local all = {}
				for _, p in ctx.players do
					table.insert(all, p.UserId)
				end
				ranking = { all } -- draw
			end
		else
			local survivors = {}
			for p in alive do
				table.insert(survivors, p.UserId)
			end
			if #survivors > 0 then
				table.insert(ranking, survivors)
			end
			for i = #outOrder, 1, -1 do
				table.insert(ranking, outOrder[i])
			end
		end
		arena:Destroy()
		return ranking
	end,
}

return Game
