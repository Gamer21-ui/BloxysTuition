--!strict
-- Push Off: everyone gets a push glove (Push.luau) on a round platform in the sky; the platform shrinks ring by
-- ring (Config.PushOff). Pushed or fallen off = out. Last one (or team) standing wins; at the time limit, everyone
-- still on shares the win. The glove's strength comes from the question round (Config.Edges.push): the fastest
-- right answer pushes hardest, a wrong answer the weakest. Uneven teams: the smaller side gets extra lives (back
-- onto the middle), as in Falling Tiles. Same entry, payouts and caps as the other mini-games.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Rules = require(ReplicatedStorage.Shared.MiniGameRules)
local SoundKit = require(ReplicatedStorage.Shared.SoundKit)
local Common = require(script.Parent.Common)
local Push = require(script.Parent.Push)
local PushPlatform = require(ServerScriptService.Server.Builders.Arena.PushPlatform)

local Game: Common.Game = {
	name = "PushOff",
	run = function(ctx: Common.Context): { { number } }
		local C = Config.PushOff
		local arena, discs = PushPlatform(ctx.origin)
		arena.Parent = workspace
		local alive: { [Player]: boolean } = {}
		local lives = Rules.extraLives(ctx.teams)
		local outOrder: { { number } } = {}

		-- spawns: a ring inside the second disc, facing in (team mode: two sides)
		local spawnAt: { [Player]: CFrame } = {}
		local r = C.Rings[2] / 2 - 5
		if ctx.teams then
			spawnAt = Common.teamSpawns(ctx.origin * CFrame.new(0, 1, 0), ctx.players, ctx.teams, r)
		else
			for i, cf in Common.ring(ctx.origin * CFrame.new(0, 1, 0), #ctx.players, r) do
				spawnAt[ctx.players[i]] = cf
			end
		end
		for _, p in ctx.players do
			Common.teleport(p, spawnAt[p])
			Common.freeze(p, true)
			Common.outline(p, ctx.teams and ctx.teams[p.UserId] or nil)
			alive[p] = true
			local extra = lives[p.UserId] or 0
			if extra > 0 then
				ctx.toast(p, string.format("Your team has fewer players, so you get %d extra life%s.", extra, if extra == 1 then "" else "s"))
			end
		end

		local pushes = Push.arm({
			players = ctx.players,
			tiers = ctx.tiers,
			teams = ctx.teams,
			isIn = function(p: Player): boolean
				return alive[p] == true
			end,
		})
		Common.countdown(ctx)
		for _, p in ctx.players do
			Common.freeze(p, false)
			pushes.equip(p)
		end

		-- the rings drop from the outside in; the last disc always stays
		local nextRing = 1
		local function dropRing(i: number)
			local disc = discs[i]
			if not disc then
				return
			end
			for _, part in arena:GetDescendants() do
				if part:IsA("BasePart") and part:GetAttribute("Ring") == i then
					part.Color = Theme.Color.Danger
					part.Material = Enum.Material.Neon
				end
			end
			SoundKit.effect("TileWarn", disc)
			task.delay(C.WarnSeconds, function()
				SoundKit.effectAt("RingDrop", disc.Position)
				for _, part in arena:GetDescendants() do
					if part:IsA("BasePart") and part:GetAttribute("Ring") == i then
						part.Anchored = false
						part.CanCollide = false
						task.delay(3, function()
							part:Destroy()
						end)
					end
				end
			end)
		end

		local started = os.clock()
		while Common.sidesLeft(ctx, alive) > 1 and os.clock() - started < C.Seconds do
			local t = os.clock() - started
			if nextRing < #discs and t >= C.ShrinkFrom + (nextRing - 1) * C.ShrinkEvery - C.WarnSeconds then
				dropRing(nextRing)
				ctx.status(if nextRing == #discs - 1 then "Only the middle is left!" else "The edge is falling!")
				nextRing += 1
			else
				ctx.status(string.format("Push them off! %ds", math.ceil(C.Seconds - t)))
			end
			-- who fell?
			local fell = {}
			for p in alive do
				local root = Common.root(p)
				if not Common.alive(p) or not root or root.Position.Y < ctx.origin.Y - C.FallDepth then
					local extra = lives[p.UserId] or 0
					if extra > 0 and Common.alive(p) then
						lives[p.UserId] = extra - 1
						Common.teleport(p, ctx.origin * CFrame.new(math.random(-2, 2), 1, math.random(-2, 2)))
						pushes.equip(p)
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
					local by = pushes.lastPusher(p)
					if by and by ~= p then
						for _, other in ctx.players do
							if Common.present(other) and other ~= p then
								ctx.toast(other, string.format("%s pushed %s off!", by.DisplayName, p.DisplayName))
							end
						end
					end
					ctx.out(p)
				end
				table.insert(outOrder, group)
			end
			task.wait(0.1)
		end

		local ranking = Common.lastStanding(ctx, alive, outOrder)
		pushes.stop()
		arena:Destroy()
		return ranking
	end,
}

return Game
