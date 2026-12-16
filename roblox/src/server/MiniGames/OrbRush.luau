--!strict
-- Orb Rush: grab glowing orbs in a walled arena for 60 seconds. Gold orbs are worth 3.
-- Most points wins (team mode: team total). Works for 1v1, team and ffa.
-- Gear from the question round (Config.Edges.orb_rush): an orb magnet that pulls in nearby orbs; the top tier's
-- reaches further, its orbs count 1.5x and it runs a little faster.
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Common = require(script.Parent.Common)
local OrbField = require(ServerScriptService.Server.Builders.Arena.OrbField)
local Kit = require(ServerScriptService.Server.Builders.Kit)
local Theme = require(ReplicatedStorage.Shared.Theme)

local SIZE = 90
local SECONDS = 60
local MAX_ORBS = 18

local Game: Common.Game = {
	name = "OrbRush",
	run = function(ctx: Common.Context): { { number } }
		local arena = OrbField(ctx.origin, SIZE)
		arena.Parent = workspace
		local orbs = Instance.new("Folder")
		orbs.Name = "Orbs"
		orbs.Parent = arena

		local score: { [number]: number } = {}
		local byCharacter: { [Model]: Player } = {}
		local spawnAt: { [Player]: CFrame } = {}
		if ctx.teams then
			spawnAt = Common.teamSpawns(ctx.origin, ctx.players, ctx.teams, SIZE / 2 - 8)
		else
			for i, cf in Common.ring(ctx.origin, #ctx.players, SIZE / 2 - 8) do
				spawnAt[ctx.players[i]] = cf
			end
		end
		for _, p in ctx.players do
			score[p.UserId] = 0
			Common.teleport(p, spawnAt[p])
			Common.freeze(p, true)
			Common.outline(p, ctx.teams and ctx.teams[p.UserId] or nil)
			if p.Character then
				byCharacter[p.Character] = p
			end
			local hc = ctx.handicap[p.UserId] or 1
			if hc > 1 then
				ctx.toast(p, string.format("Your team has fewer players, so your orbs count %.3gx.", hc))
			end
		end
		-- someone who resets comes back into the arena
		local conns = {}
		for _, p in ctx.players do
			table.insert(conns, p.CharacterAdded:Connect(function(c)
				byCharacter[c] = p
				task.wait(0.2)
				Common.teleport(p, spawnAt[p])
				Common.outline(p, ctx.teams and ctx.teams[p.UserId] or nil)
				Common.applyMove(p, Common.edge(ctx, "orb_rush", p).Speed, nil)
			end))
		end

		local take: (BasePart, Player) -> ()
		local teams = ctx.teams
		local function sendScores()
			local list = {}
			for _, p in ctx.players do
				table.insert(list, { name = p.DisplayName, score = math.floor(score[p.UserId] * 10 + 0.5) / 10, team = (teams or {} :: { [number]: number })[p.UserId] })
			end
			ctx.send("score", list)
		end

		-- an orb is worth its points x the player's gear (Config.Edges.orb_rush) x the uneven-teams handicap
		take = function(orb: BasePart, p: Player)
			if orb:GetAttribute("Taken") or not Common.alive(p) then
				return
			end
			orb:SetAttribute("Taken", true)
			local e = Common.edge(ctx, "orb_rush", p)
			score[p.UserId] += (orb:GetAttribute("Points") :: number) * (e.Points or 1) * (ctx.handicap[p.UserId] or 1)
			Common.sfx(ctx, if (orb:GetAttribute("Points") :: number) > 1 then "GoldOrb" else "Orb", p)
			orb:Destroy()
			sendScores()
		end

		local rng = Random.new()
		local function spawnOrb()
			local gold = rng:NextNumber() < 0.15
			local x = rng:NextNumber(-SIZE / 2 + 4, SIZE / 2 - 4)
			local z = rng:NextNumber(-SIZE / 2 + 4, SIZE / 2 - 4)
			local orb = Kit.glow(Kit.ball(orbs, if gold then 2.6 else 2, Kit.at(ctx.origin, x, 2.5, z), if gold then Theme.Color.Gold else Theme.Color.Glow), if gold then Theme.Color.Gold else Theme.Color.Glow, 8)
			orb.CanCollide = false
			orb:SetAttribute("Points", if gold then 3 else 1)
			orb.Touched:Connect(function(hit)
				local model = hit:FindFirstAncestorOfClass("Model")
				local p = model and byCharacter[model]
				if p then
					take(orb, p)
				end
			end)
		end

		Common.countdown(ctx)
		for _, p in ctx.players do
			Common.freeze(p, false)
			Common.applyMove(p, Common.edge(ctx, "orb_rush", p).Speed, nil)
		end
		sendScores()
		local started = os.clock()
		-- orb magnets: orbs in range glide to the player and count when they arrive
		local running = true
		task.spawn(function()
			while running do
				for _, p in ctx.players do
					local reach = Common.edge(ctx, "orb_rush", p).Magnet or 0
					local root = Common.root(p)
					if reach > 0 and root and Common.alive(p) then
						for _, o in orbs:GetChildren() do
							if o:IsA("BasePart") and not o:GetAttribute("Taken") then
								local d = (o.Position - root.Position).Magnitude
								if d < 3 then
									take(o, p)
								elseif d <= reach then
									o.Position = o.Position:Lerp(root.Position, 0.35)
								end
							end
						end
					end
				end
				task.wait(0.1)
			end
		end)
		while os.clock() - started < SECONDS do
			local left = math.ceil(SECONDS - (os.clock() - started))
			ctx.status(string.format("Grab the orbs! %ds", left))
			while #orbs:GetChildren() < MAX_ORBS do
				spawnOrb()
			end
			task.wait(0.5)
		end
		running = false
		for _, c in conns do
			c:Disconnect()
		end

		-- ranking
		local ranking: { { number } } = {}
		if ctx.teams then
			local total = { 0, 0 }
			for _, p in ctx.players do
				local t = ctx.teams[p.UserId] or 1
				total[t] += score[p.UserId]
			end
			local a, b = {}, {}
			for _, p in ctx.players do
				table.insert(if ctx.teams[p.UserId] == 1 then a else b, p.UserId)
			end
			if total[1] == total[2] then
				local all = table.move(b, 1, #b, #a + 1, table.clone(a))
				ranking = { all }
			elseif total[1] > total[2] then
				ranking = { a, b }
			else
				ranking = { b, a }
			end
		else
			local ids = {}
			for _, p in ctx.players do
				table.insert(ids, p.UserId)
			end
			table.sort(ids, function(x, y)
				return score[x] > score[y]
			end)
			local last: number? = nil
			for _, id in ids do
				if last ~= nil and score[id] == last then
					table.insert(ranking[#ranking], id)
				else
					table.insert(ranking, { id })
				end
				last = score[id]
			end
		end
		arena:Destroy()
		return ranking
	end,
}

return Game
