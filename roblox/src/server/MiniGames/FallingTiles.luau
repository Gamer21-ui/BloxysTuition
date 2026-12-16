--!strict
-- Falling Tiles: everyone stands on a grid of tiles; tiles flash and drop, faster and faster.
-- Last one standing wins (team mode: last team with someone standing). Works for 1v1, team and ffa.
-- Gear from the question round (Config.Edges.falling_tiles): faster feet and higher jumps; the top tier also has a
-- safety net that catches one fall (back onto a tile that isn't falling).
local ServerScriptService = game:GetService("ServerScriptService")

local Common = require(script.Parent.Common)
local Rules = require(game:GetService("ReplicatedStorage").Shared.MiniGameRules)
local TileFloor = require(ServerScriptService.Server.Builders.Arena.TileFloor)
local Theme = require(game:GetService("ReplicatedStorage").Shared.Theme)
local SoundKit = require(game:GetService("ReplicatedStorage").Shared.SoundKit)

local COLS, ROWS, TILE = 9, 9, 8
local MAX_SECONDS = 150

local Game: Common.Game = {
	name = "FallingTiles",
	run = function(ctx: Common.Context): { { number } }
		local arena, tiles = TileFloor(ctx.origin, COLS, ROWS, TILE)
		arena.Parent = workspace
		local alive: { [Player]: boolean } = {}
		local lives = Rules.extraLives(ctx.teams) -- uneven teams: the smaller side gets extra lives
		for _, p in ctx.players do -- the question round's top tier: a safety net (Config.Edges.falling_tiles)
			lives[p.UserId] = (lives[p.UserId] or 0) + (Common.edge(ctx, "falling_tiles", p).Lives or 0)
		end
		local outOrder: { { number } } = {} -- groups, first out first

		-- spawn everyone on the middle ring of tiles
		local spawns = Common.ring(ctx.origin * CFrame.new(0, 1, 0), #ctx.players, 18)
		for i, p in ctx.players do
			Common.teleport(p, spawns[i])
			Common.freeze(p, true)
			Common.outline(p, ctx.teams and ctx.teams[p.UserId] or nil)
			alive[p] = true
			local short = (Rules.extraLives(ctx.teams))[p.UserId] or 0
			if short > 0 then
				ctx.toast(p, string.format("Your team has fewer players, so you get %d extra life%s.", short, if short == 1 then "" else "s"))
			end
		end
		Common.countdown(ctx)
		ctx.status("Go! Keep moving!")
		for _, p in ctx.players do
			Common.freeze(p, false)
			local e = Common.edge(ctx, "falling_tiles", p)
			Common.applyMove(p, e.Speed, e.Jump)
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
				for i = 1, batch do
					if #remaining == 0 then
						break
					end
					local tile = table.remove(remaining, math.random(1, #remaining)) :: BasePart
					tile.Color = Theme.Color.Danger
					tile.Material = Enum.Material.Neon
					-- one warning and one drop sound per batch, at its first tile (several at once would be noise)
					if i == 1 then
						SoundKit.effect("TileWarn", tile)
					end
					task.delay(0.9, function()
						if tile.Parent then
							if i == 1 then
								SoundKit.effectAt("TileDrop", tile.Position)
							end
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
					local extra = lives[p.UserId] or 0
					if extra > 0 and Common.alive(p) and #remaining > 0 then
						-- an extra life: back onto a tile that isn't falling yet
						lives[p.UserId] = extra - 1
						local tile = remaining[math.random(1, #remaining)]
						Common.teleport(p, CFrame.new(tile.Position + Vector3.new(0, 1, 0)))
						ctx.toast(p, if extra - 1 > 0 then "Extra life used! " .. (extra - 1) .. " left." else "Extra life used!")
					else
						table.insert(fell, p)
					end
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
