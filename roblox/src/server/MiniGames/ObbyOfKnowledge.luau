--!strict
-- Obby of Knowledge: a sky course (Builders/Arena/ObbyCourse) with question gates. Stand in front of a gate and a
-- question comes up (the website's question bank for your subjects first, general ones if it has none): right =
-- you're through, wrong = wait a moment and get another. Fall off = back to your last gate. First to the finish
-- wins; at the time limit, most gates passed (then who got there first). Teams: the higher average progress.
-- Gear from the question round (Config.Edges.obby): speed and jump; the top tier's Hall Pass opens one gate free.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config)
local Rules = require(ReplicatedStorage.Shared.MiniGameRules)
local QuestionPick = require(ReplicatedStorage.Shared.QuestionPick)
local Common = require(script.Parent.Common)
local QuizRound = require(script.Parent.QuizRound)
local Questions = require(script.Parent.Questions)
local ObbyCourse = require(ServerScriptService.Server.Builders.Arena.ObbyCourse)

local O = Config.Obby

local function inside(cf: CFrame, size: Vector3, pos: Vector3): boolean
	local p = cf:PointToObjectSpace(pos)
	return math.abs(p.X) <= size.X / 2 and math.abs(p.Y) <= size.Y / 2 and math.abs(p.Z) <= size.Z / 2
end

local Game: Common.Game = {
	name = "ObbyOfKnowledge",
	run = function(ctx: Common.Context): { { number } }
		local course, layout = ObbyCourse(ctx.origin, O.Gates)
		course.Parent = workspace
		local gates = layout.gates

		local reached: { [Player]: number } = {}
		local lastAt: { [Player]: number } = {}
		local finishedAt: { [Player]: number } = {}
		local busy: { [Player]: boolean } = {}
		local passes: { [Player]: number } = {}
		local answers: { [Player]: { QuizRound.Answer } } = {}
		local nextQ: { [Player]: number } = {}
		local conns: { RBXScriptConnection } = {}

		-- where a player comes back after a fall: after the last gate they passed, or the start
		local function spawnFor(p: Player, i: number): CFrame
			local base = if reached[p] > 0 then gates[reached[p]].pass else layout.start
			return base * CFrame.new(((i - 1) % 4 - 1.5) * 4, 0, 0)
		end
		local function gear(p: Player)
			local e = Common.edge(ctx, "obby", p)
			Common.applyMove(p, e.Speed, e.Jump)
		end

		for i, p in ctx.players do
			reached[p], lastAt[p], answers[p], nextQ[p] = 0, 0, {}, 1
			passes[p] = Common.edge(ctx, "obby", p).Passes or 0
			Common.teleport(p, spawnFor(p, i))
			Common.freeze(p, true)
			Common.outline(p, ctx.teams and ctx.teams[p.UserId] or nil)
			table.insert(conns, p.CharacterAdded:Connect(function()
				task.wait(0.2)
				Common.teleport(p, spawnFor(p, i))
				Common.outline(p, ctx.teams and ctx.teams[p.UserId] or nil)
				gear(p)
			end))
		end
		-- plenty of questions each (more than the gates: a wrong answer means another one)
		local qs = Questions.forPlayers(ctx.players, 10, ctx.scope :: any)

		Common.countdown(ctx)
		for _, p in ctx.players do
			Common.freeze(p, false)
			gear(p)
			if passes[p] > 0 then
				ctx.toast(p, "Your Hall Pass opens one gate without a question.")
			end
		end
		local clock0 = os.clock()

		local function pass(p: Player, gate: number)
			reached[p] = gate
			lastAt[p] = os.clock() - clock0
			Common.teleport(p, gates[gate].pass)
			Common.sfx(ctx, "GateOpen", p)
			ctx.toast(p, string.format("Gate %d open!", gate))
		end

		local function atGate(p: Player, gate: number)
			busy[p] = true
			if passes[p] > 0 then
				passes[p] -= 1
				ctx.toast(p, "Hall Pass used.")
				pass(p, gate)
				busy[p] = false
				return
			end
			local list = qs[p] or {}
			local q: QuestionPick.Question? = if #list > 0 then list[(nextQ[p] - 1) % #list + 1] else nil
			nextQ[p] += 1
			if not q then
				pass(p, gate) -- no questions at all (shouldn't happen: general ones are always there)
				busy[p] = false
				return
			end
			Common.freeze(p, true)
			local a = Questions.ask(ctx.sendTo, p, q, O.GateSeconds, "Gate " .. gate, gate, #gates)
			if a then
				table.insert(answers[p], a)
			end
			if Common.present(p) then
				if a and a.choice == q.correct then
					Common.freeze(p, false)
					gear(p)
					pass(p, gate)
				else
					ctx.sendTo(p, "status", { text = string.format("Not quite. Another question in %ds...", O.WrongWaitSeconds) })
					task.wait(O.WrongWaitSeconds)
					Common.freeze(p, false)
					gear(p)
				end
			end
			busy[p] = false
		end

		while os.clock() - clock0 < O.Seconds do
			local left = 0
			for i, p in ctx.players do
				if not Common.present(p) or finishedAt[p] then
					continue
				end
				left += 1
				local root = Common.root(p)
				if busy[p] or not root then
					continue
				end
				local pos = (root :: BasePart).Position
				if pos.Y < ctx.origin.Y - O.FallDepth then
					Common.teleport(p, spawnFor(p, i))
				elseif reached[p] < #gates and inside(gates[reached[p] + 1].zone, gates[reached[p] + 1].zoneSize, pos) then
					task.spawn(atGate, p, reached[p] + 1)
				elseif reached[p] == #gates and inside(layout.finish, layout.finishSize, pos) then
					finishedAt[p] = os.clock() - clock0
					ctx.toast(p, "Finished!")
					ctx.send("status", { text = p.DisplayName .. " reached the finish!" })
					Common.sfx(ctx, "Finish")
				end
			end
			if left == 0 then
				break
			end
			ctx.status(string.format("Obby of Knowledge: %ds", math.ceil(O.Seconds - (os.clock() - clock0))))
			task.wait(0.15)
		end

		for _, c in conns do
			c:Disconnect()
		end
		for _, p in ctx.players do
			QuizRound.close(p)
		end
		Questions.report(ctx.matchId, answers, "obby")
		local racers: { Rules.Racer } = {}
		for _, p in ctx.players do
			table.insert(racers, { id = p.UserId, reached = reached[p], finishedAt = finishedAt[p], lastAt = lastAt[p], team = ctx.teams and ctx.teams[p.UserId] or nil })
		end
		local ranking = Rules.raceRank(racers, ctx.teams ~= nil)
		course:Destroy()
		return ranking
	end,
}

return Game
