--!strict
-- Quiz Battle: a fight with books on a floating round stage. The question round before it (MiniGameService: 3
-- questions from each player's own O/AS/A Level subjects) decides the book: a Notebook (normal), a Textbook (a bit
-- better) or, for the fastest with the most right, the Golden Encyclopedia (overpowered). Numbers: Config.Edges.fight.
-- Knocked off the stage or out of health = out. Last one (or team) standing wins; when time runs out, the most
-- health left (as a share of their maximum) wins. Same entry, payouts and caps as the other mini-games.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Rules = require(ReplicatedStorage.Shared.QuizBattleRules)
local SoundKit = require(ReplicatedStorage.Shared.SoundKit)
local Common = require(script.Parent.Common)
local QuizStage = require(ServerScriptService.Server.Builders.Arena.QuizStage)

local Q = Config.QuizBattle

-- ---------------------------------------------------------------- the book weapon

-- tier 1 a Notebook in the team colour, 2 a bigger Textbook, 3 the glowing Golden Encyclopedia
local function makeBook(color: Color3, tier: number, name: string): Tool
	local grow = if tier == 3 then 1.5 elseif tier == 2 then 1.2 else 1
	local tool = Instance.new("Tool")
	tool.Name = "Quiz Book"
	tool.ToolTip = name .. ": click to swing"
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.GripPos = Vector3.new(0, -0.6, 0)
	local h = Instance.new("Part")
	h.Name = "Handle"
	h.Size = Vector3.new(0.5, 1.8, 1.4) * grow
	h.Color = if tier == 3 then Theme.Color.Gold elseif tier == 2 then color:Lerp(Color3.new(0, 0, 0), 0.35) else color
	h.Material = if tier == 3 then Enum.Material.Neon else Enum.Material.SmoothPlastic
	h.CanCollide = false
	h.Massless = true
	h.Parent = tool
	local pages = Instance.new("Part")
	pages.Name = "Pages"
	pages.Size = Vector3.new(0.4, 1.6, 1.25) * grow
	pages.Color = Theme.Color.White
	pages.CanCollide = false
	pages.Massless = true
	pages.CFrame = h.CFrame * CFrame.new(0.06 * grow, 0, 0.1 * grow)
	pages.Parent = tool
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = h
	weld.Part1 = pages
	weld.Parent = h
	if tier == 3 then
		local light = Instance.new("PointLight")
		light.Color = Theme.Color.Gold
		light.Range = 10
		light.Brightness = 2
		light.Parent = h
	end
	return tool
end

local function knock(target: BasePart, dir: Vector3, power: number)
	local att = Instance.new("Attachment")
	att.Parent = target
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.MaxForce = 1e6
	lv.VectorVelocity = dir * Q.Knockback * power + Vector3.new(0, 18, 0)
	lv.Parent = target
	Debris:AddItem(lv, 0.15)
	Debris:AddItem(att, 0.15)
end

-- ---------------------------------------------------------------- the game

local Game: Common.Game = {
	name = "QuizBattle",
	run = function(ctx: Common.Context): { { number } }
		local stage = QuizStage(ctx.origin, Q.ArenaSize)
		stage.Parent = workspace
		local r = Q.ArenaSize / 2
		local teams = ctx.teams

		-- spawns and freeze
		local spawnAt: { [Player]: CFrame } = {}
		if teams then
			spawnAt = Common.teamSpawns(ctx.origin, ctx.players, teams, r - 10)
		else
			for i, cf in Common.ring(ctx.origin, #ctx.players, r - 10) do
				spawnAt[ctx.players[i]] = cf
			end
		end
		for _, p in ctx.players do
			Common.teleport(p, spawnAt[p])
			Common.freeze(p, true)
			Common.outline(p, teams and teams[p.UserId] or nil)
		end

		-- the gear from the question round
		local edge: { [number]: { [string]: any } } = {}
		local out: { [number]: number } = {}
		local tools: { [Player]: Tool } = {}
		local conns: { RBXScriptConnection } = {}
		local lastSwing: { [Player]: number } = {}
		local clock0 = os.clock()
		local function isOut(p: Player): boolean
			return out[p.UserId] ~= nil
		end
		local function knockOut(p: Player)
			if isOut(p) then
				return
			end
			out[p.UserId] = os.clock() - clock0
			local t = tools[p]
			if t then
				t:Destroy()
			end
			ctx.out(p)
		end

		for _, p in ctx.players do
			local tier = ctx.tiers[p.UserId] or 1
			local e = table.clone(Common.edge(ctx, "fight", p))
			local hc = ctx.handicap[p.UserId] or 1
			if hc > 1 then -- uneven teams: the smaller side gets more health
				e.Health = math.floor(e.Health * hc + 0.5)
				ctx.toast(p, string.format("Your team has fewer players, so you get %.3gx health.", hc))
			end
			edge[p.UserId] = e
			local h = Common.humanoid(p)
			if h then
				h.MaxHealth = e.Health
				h.Health = e.Health
				table.insert(conns, h.Died:Connect(function()
					knockOut(p)
				end))
			end
			-- the book
			local tool = makeBook(if teams and teams[p.UserId] == 2 then Theme.Color.TeamB else Theme.Color.TeamA, tier, e.Name)
			tools[p] = tool
			table.insert(conns, tool.Activated:Connect(function()
				if isOut(p) or not Common.alive(p) or os.clock() - (lastSwing[p] or 0) < Q.HitCooldown then
					return
				end
				lastSwing[p] = os.clock()
				local anim = Instance.new("StringValue")
				anim.Name = "toolanim"
				anim.Value = "Slash"
				anim.Parent = tool
				Debris:AddItem(anim, 0.5)
				local handle = tool:FindFirstChild("Handle")
				if handle then
					SoundKit.effect("Swing", handle) -- heard nearby; a Hit follows if it lands
				end
				local me = Common.root(p)
				if not me then
					return
				end
				local best: Player? = nil
				local bestDist = edge[p.UserId].Reach
				for _, other in ctx.players do
					local them = Common.root(other)
					local sameTeam = teams ~= nil and (teams :: { [number]: number })[other.UserId] == (teams :: { [number]: number })[p.UserId]
					if other ~= p and them and not isOut(other) and not sameTeam and Common.alive(other) then
						local offset = them.Position - me.Position
						local dist = offset.Magnitude
						if dist <= bestDist and (dist < 2 or offset.Unit:Dot(me.CFrame.LookVector) > 0.2) then
							best, bestDist = other, dist
						end
					end
				end
				if best then
					local h2 = Common.humanoid(best)
					local them = Common.root(best)
					if h2 and them then
						local damage = Q.BaseDamage * edge[p.UserId].Damage
						h2:TakeDamage(damage)
						-- the hit sound: heavier with more damage (the Golden Encyclopedia's hits are the biggest)
						SoundKit.hit(best.Character, damage, Q.BaseDamage * Config.Edges.fight[3].Damage)
						local flat = Vector3.new(them.Position.X - me.Position.X, 0, them.Position.Z - me.Position.Z)
						knock(them, if flat.Magnitude > 0.01 then flat.Unit else me.CFrame.LookVector, edge[p.UserId].Knockback)
					end
				end
			end))
			local backpack = p:FindFirstChildOfClass("Backpack")
			if backpack then
				tool.Parent = backpack
			end
		end

		Common.countdown(ctx)
		for _, p in ctx.players do
			Common.freeze(p, false)
			local h = Common.humanoid(p)
			local tool = p:FindFirstChildOfClass("Backpack") and (p:FindFirstChildOfClass("Backpack") :: Backpack):FindFirstChild("Quiz Book")
			if h and tool then
				h:EquipTool(tool :: Tool)
			end
		end

		-- 3. fight
		clock0 = os.clock()
		while os.clock() - clock0 < Q.FightSeconds do
			for _, p in ctx.players do
				local root = Common.root(p)
				if not isOut(p) and (not Common.alive(p) or not root or (root :: BasePart).Position.Y < ctx.origin.Y - 15) then
					knockOut(p)
				end
			end
			-- standing: one player left, or one team left
			local sides: { [number]: boolean } = {}
			local standing = 0
			for _, p in ctx.players do
				if not isOut(p) then
					standing += 1
					sides[if teams then teams[p.UserId] or 1 else p.UserId] = true
				end
			end
			local sideCount = 0
			for _ in sides do
				sideCount += 1
			end
			if sideCount <= 1 then
				break
			end
			ctx.status(string.format("Battle! %ds  (%d standing)", math.ceil(Q.FightSeconds - (os.clock() - clock0)), standing))
			task.wait(0.25)
		end

		-- ranking
		local fighters: { Rules.Fighter } = {}
		for _, p in ctx.players do
			local h = Common.humanoid(p)
			local share = if h and h.MaxHealth > 0 then math.clamp(h.Health / h.MaxHealth, 0, 1) else 0
			table.insert(fighters, { id = p.UserId, outAt = out[p.UserId], healthShare = share, team = teams and teams[p.UserId] or nil })
		end
		local ranking = Rules.rank(fighters, teams ~= nil)

		-- tidy up: books away, health back to normal
		for _, c in conns do
			c:Disconnect()
		end
		for _, t in tools do
			t:Destroy() -- (destroying twice is harmless)
		end
		for _, p in ctx.players do
			local h = Common.humanoid(p)
			if h and h.Health > 0 then
				h.MaxHealth = 100
				h.Health = 100
			end
		end
		stage:Destroy()
		return ranking
	end,
}

return Game
