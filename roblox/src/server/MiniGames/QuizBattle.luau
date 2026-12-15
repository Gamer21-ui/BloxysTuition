--!strict
-- Quiz Battle: first a short question round, each player answering questions from their OWN O/AS/A Level
-- subjects (from the website; general questions if it has none for them), then a fight on a round stage.
-- Every right answer gives an edge in the fight: more health and harder hits (Config.QuizBattle).
-- Knocked off the stage or out of health = out. Last one (or team) standing wins; when time runs out, the most
-- health left (as a share of their maximum) wins. Same entry, payouts and caps as the other mini-games.
-- The answers go to the website afterwards (proposed "quiz_answers": XP for right answers, the mistakes tab).
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Rules = require(ReplicatedStorage.Shared.QuizBattleRules)
local Common = require(script.Parent.Common)
local QuizRound = require(script.Parent.QuizRound)
local Fallback = require(script.Parent.QuizFallback)
local QuizStage = require(ServerScriptService.Server.Builders.Arena.QuizStage)
local Api = require(ServerScriptService.Server.Services.Api)

local Q = Config.QuizBattle

-- ---------------------------------------------------------------- questions

local function shuffled<T>(list: { T }): { T }
	local out = table.clone(list)
	for i = #out, 2, -1 do
		local j = math.random(1, i)
		out[i], out[j] = out[j], out[i]
	end
	return out
end

-- the player's own subjects first (tutor's revision, then their bank), then any subject, then general questions
local function questionsFor(player: Player, count: number): { QuizRound.Question }
	local list: { QuizRound.Question } = {}
	local seen: { [string]: boolean } = {}
	local function add(q: QuizRound.Question)
		if #list < count and not seen[q.id] and #q.options >= 2 and q.correct >= 0 and q.correct < #q.options then
			seen[q.id] = true
			table.insert(list, q)
		end
	end
	local okOwn, rOwn, own = pcall(Api.speedupQuestions, player.UserId, count)
	if okOwn and rOwn.ok and own then
		for _, q in own do
			add({ id = q.id, prompt = q.prompt, options = q.options, correct = q.correct, explanation = q.explanation, topic = q.topic, fromSite = true })
		end
	end
	if #list < count then
		local okAny, rAny = pcall(Api.questions, player.UserId, count)
		if okAny and rAny.ok and type(rAny.data) == "table" then
			for _, q in rAny.data do
				if type(q) == "table" and type(q.id) == "string" and type(q.prompt) == "string" and type(q.options) == "table" and tonumber(q.correct) then
					local options = {}
					for _, o in q.options do
						table.insert(options, tostring(o))
					end
					add({ id = q.id, prompt = q.prompt, options = options, correct = tonumber(q.correct) :: number, explanation = if type(q.explanation) == "string" then q.explanation else nil, topic = if type(q.chapter) == "string" then q.chapter else nil, fromSite = true })
				end
			end
		end
	end
	for _, q in shuffled(Fallback) do
		add({ id = q.id, prompt = q.prompt, options = q.options, correct = q.correct, explanation = q.explanation, topic = q.topic, fromSite = false })
	end
	return list
end

-- ---------------------------------------------------------------- the book weapon

local function makeBook(color: Color3): Tool
	local tool = Instance.new("Tool")
	tool.Name = "Quiz Book"
	tool.ToolTip = "Click to swing"
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.GripPos = Vector3.new(0, -0.6, 0)
	local h = Instance.new("Part")
	h.Name = "Handle"
	h.Size = Vector3.new(0.5, 1.8, 1.4)
	h.Color = color
	h.Material = Enum.Material.SmoothPlastic
	h.CanCollide = false
	h.Massless = true
	h.Parent = tool
	local pages = Instance.new("Part")
	pages.Name = "Pages"
	pages.Size = Vector3.new(0.4, 1.6, 1.25)
	pages.Color = Theme.Color.White
	pages.CanCollide = false
	pages.Massless = true
	pages.CFrame = h.CFrame * CFrame.new(0.06, 0, 0.1)
	pages.Parent = tool
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = h
	weld.Part1 = pages
	weld.Parent = h
	return tool
end

local function knock(target: BasePart, dir: Vector3)
	local att = Instance.new("Attachment")
	att.Parent = target
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.MaxForce = 1e6
	lv.VectorVelocity = dir * Q.Knockback + Vector3.new(0, 18, 0)
	lv.Parent = target
	Debris:AddItem(lv, 0.15)
	Debris:AddItem(att, 0.15)
end

-- ---------------------------------------------------------------- the game

local Game: Common.Game = {
	name = "QuizBattle",
	label = "Quiz Battle",
	blurb = "Answer your revision questions, then battle! Every right answer makes you tougher and hit harder.",
	modes = { ["1v1"] = true, team = true, ffa = true },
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

		-- 1. questions (fetched for everyone at once)
		ctx.status("Getting your questions...")
		local qs: { [Player]: { QuizRound.Question } } = {}
		for _, p in ctx.players do
			task.spawn(function()
				qs[p] = questionsFor(p, Q.Questions)
			end)
		end
		local waited = 0
		while waited < 10 do
			local all = true
			for _, p in ctx.players do
				if not qs[p] and Common.present(p) then
					all = false
				end
			end
			if all then
				break
			end
			task.wait(0.25)
			waited += 0.25
		end

		local answers: { [Player]: { QuizRound.Answer } } = {}
		local right: { [number]: number } = {}
		for _, p in ctx.players do
			answers[p] = {}
			right[p.UserId] = 0
		end
		for i = 1, Q.Questions do
			for _, p in ctx.players do
				local q = qs[p] and qs[p][i]
				if q and Common.present(p) then
					QuizRound.ask(p, q)
					ctx.sendTo(p, "quiz", { id = q.id, index = i, of = Q.Questions, prompt = q.prompt, options = q.options, topic = q.topic, seconds = Q.AnswerSeconds })
				end
			end
			local started = os.clock()
			while os.clock() - started < Q.AnswerSeconds do
				local all = true
				for _, p in ctx.players do
					if qs[p] and qs[p][i] and Common.present(p) and not QuizRound.answered(p) then
						all = false
					end
				end
				if all then
					break
				end
				ctx.status(string.format("Question %d of %d: %ds", i, Q.Questions, math.ceil(Q.AnswerSeconds - (os.clock() - started))))
				task.wait(0.2)
			end
			for _, p in ctx.players do
				local a = QuizRound.close(p)
				if a then
					table.insert(answers[p], a)
					local ok = a.choice == a.question.correct
					if ok then
						right[p.UserId] += 1
					end
					if Common.present(p) then
						ctx.sendTo(p, "quizResult", { id = a.question.id, right = ok, correct = a.question.correct, explanation = a.question.explanation, total = right[p.UserId] })
					end
				end
			end
			task.wait(1.6)
		end

		-- the answers go to the website in the background (XP for right ones, mistakes tab); test-only questions don't
		if Api.canUse("quiz_answers") then
			for _, p in ctx.players do
				local list = {}
				for _, a in answers[p] do
					if a.question.fromSite then
						table.insert(list, { question_id = a.question.id, choice = a.choice, ms = a.ms })
					end
				end
				if #list > 0 then
					task.spawn(Api.quizAnswers, p.UserId, ctx.matchId, list)
				end
			end
		end

		-- 2. the edge
		local edge: { [number]: Rules.Edge } = {}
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
			local e = Rules.edge(right[p.UserId])
			edge[p.UserId] = e
			local h = Common.humanoid(p)
			if h then
				h.MaxHealth = e.health
				h.Health = e.health
				table.insert(conns, h.Died:Connect(function()
					knockOut(p)
				end))
			end
			ctx.sendTo(p, "edge", { right = e.right, of = Q.Questions, health = e.health, damage = e.damage })
			-- the book
			local tool = makeBook(if teams and teams[p.UserId] == 2 then Theme.Color.TeamB else Theme.Color.TeamA)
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
				local me = Common.root(p)
				if not me then
					return
				end
				local best: Player? = nil
				local bestDist = Q.HitRange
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
						h2:TakeDamage(Q.BaseDamage * edge[p.UserId].damage)
						local flat = Vector3.new(them.Position.X - me.Position.X, 0, them.Position.Z - me.Position.Z)
						knock(them, if flat.Magnitude > 0.01 then flat.Unit else me.CFrame.LookVector)
					end
				end
			end))
			local backpack = p:FindFirstChildOfClass("Backpack")
			if backpack then
				tool.Parent = backpack
			end
		end

		for n = 3, 1, -1 do
			ctx.status(tostring(n))
			task.wait(1)
		end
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
