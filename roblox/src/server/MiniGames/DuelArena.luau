--!strict
-- Duel Arena (1v1): a revision duel. Both players start on podiums facing each other; every round both get a
-- question from their own subjects at the same time. The first right answer strikes the other for full damage,
-- a slower right answer for half (Config.Duel); wrong = no strike. Out of duel health = beaten; after the last
-- round, the most health left (as a share of their maximum) wins, equal = a draw. Health and strike power come
-- from the fight gear the question round gave (Config.Edges.fight). The result goes to the website's duel results
-- (proposed "duel_result"), the answers to quiz_answers. Both also have a push glove (Push.luau, as strong as
-- their question-round tier): pushed off the ring costs Config.Duel.RingOut of your duel health.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Rules = require(ReplicatedStorage.Shared.MiniGameRules)
local SoundKit = require(ReplicatedStorage.Shared.SoundKit)
local Common = require(script.Parent.Common)
local Push = require(script.Parent.Push)
local QuizRound = require(script.Parent.QuizRound)
local Questions = require(script.Parent.Questions)
local DuelRing = require(ServerScriptService.Server.Builders.Arena.DuelRing)
local Api = require(ServerScriptService.Server.Services.Api)

local D = Config.Duel

-- a health bar over the head (duel health, not the character's: nobody really dies)
local function healthBar(p: Player): (BillboardGui?, Frame?)
	local head = p.Character and p.Character:FindFirstChild("Head")
	if not head then
		return nil, nil
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "DuelHealth"
	bb.Size = UDim2.fromOffset(140, 18)
	bb.StudsOffset = Vector3.new(0, 2.6, 0)
	bb.AlwaysOnTop = true
	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Theme.Color.Night
	back.Parent = bb
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Theme.Color.Good
	fill.BorderSizePixel = 0
	fill.Parent = back
	bb.Parent = head
	return bb, fill
end

-- a glowing book flies from one player to the other
local function strikeFx(from: Player, to: Player, gold: boolean)
	local a, b = Common.root(from), Common.root(to)
	if not a or not b then
		return
	end
	local book = Instance.new("Part")
	book.Size = Vector3.new(0.6, 1.8, 1.4) * (if gold then 1.4 else 1)
	book.Color = if gold then Theme.Color.Gold else Theme.Color.Sky
	book.Material = Enum.Material.Neon
	book.Anchored = true
	book.CanCollide = false
	book.CanQuery = false
	book.CanTouch = false
	book.CFrame = CFrame.lookAt(a.Position + Vector3.new(0, 1.5, 0), b.Position)
	book.Parent = workspace
	SoundKit.effect("Shot", a) -- the bolt leaves the striker (the Hit lands on the other side)
	TweenService:Create(book, TweenInfo.new(0.35), { CFrame = CFrame.lookAt(b.Position + Vector3.new(0, 1, 0), b.Position + (b.Position - a.Position)) * CFrame.Angles(0, 0, math.pi) }):Play()
	Debris:AddItem(book, 0.45)
	local hl = Instance.new("Highlight")
	hl.FillColor = Theme.Color.Danger
	hl.FillTransparency = 0.4
	hl.OutlineTransparency = 1
	task.delay(0.35, function()
		if to.Character then
			hl.Parent = to.Character
			Debris:AddItem(hl, 0.35)
		end
	end)
end

local Game: Common.Game = {
	name = "DuelArena",
	run = function(ctx: Common.Context): { { number } }
		local ring, spots = DuelRing(ctx.origin)
		ring.Parent = workspace
		local players = { ctx.players[1], ctx.players[2] }
		local hp: { [number]: number } = {}
		local max: { [number]: number } = {}
		local power: { [number]: number } = {}
		local tier: { [number]: number } = {}
		local bars: { [number]: Frame? } = {}
		local guis: { BillboardGui? } = {}
		local answers: { [Player]: { QuizRound.Answer } } = {}
		local rights: { [number]: number } = {}

		for i, p in players do
			if not p then
				continue
			end
			local e = Common.edge(ctx, "fight", p)
			hp[p.UserId], max[p.UserId] = e.Health, e.Health
			power[p.UserId] = D.Strike * e.Damage
			tier[p.UserId] = ctx.tiers[p.UserId] or 1
			answers[p], rights[p.UserId] = {}, 0
			Common.teleport(p, spots[i])
			Common.freeze(p, true)
			local gui, fill = healthBar(p)
			table.insert(guis, gui)
			bars[p.UserId] = fill
		end
		local function redraw()
			for id, fill in bars do
				if fill then
					local share = math.clamp(hp[id] / max[id], 0, 1)
					fill.Size = UDim2.fromScale(share, 1)
					fill.BackgroundColor3 = if share > 0.5 then Theme.Color.Good elseif share > 0.25 then Theme.Color.Gold else Theme.Color.Danger
				end
			end
		end
		redraw()

		local qs = Questions.forPlayers(ctx.players, D.Rounds, ctx.scope :: any)
		Common.countdown(ctx)

		local a, b = players[1], players[2]
		-- the push glove (as strong as the question round's tier): walk the ring and push. Pushed off the ring =
		-- Config.Duel.RingOut of your duel health, and back onto your podium.
		local running = true
		local pushes = Push.arm({
			players = ctx.players,
			tiers = ctx.tiers,
			isIn = function(p: Player): boolean
				return running and Common.present(p)
			end,
			inHand = false, -- the answers strike; the glove is extra, in the hotbar
		})
		for _, p in players do
			if p then
				ctx.toast(p, "Your push glove is in your hotbar (key 1): push them off the ring for extra damage.")
			end
		end
		for _, p in players do
			if p then
				Common.freeze(p, false)
			end
		end
		task.spawn(function()
			while running do
				for i, p in players do
					local root = p and Common.root(p)
					if p and root and Common.present(p) and root.Position.Y < ctx.origin.Y - 8 and hp[p.UserId] then
						local lost = max[p.UserId] * D.RingOut
						hp[p.UserId] = math.max(0, hp[p.UserId] - lost)
						redraw()
						Common.teleport(p, spots[i])
						pushes.equip(p)
						Common.sfx(ctx, "RingOut", p)
						local by = pushes.lastPusher(p)
						ctx.status(string.format("%s %s off the ring: -%d!", p.DisplayName, if by then "was pushed" else "fell", math.floor(lost + 0.5)))
					end
				end
				task.wait(0.1)
			end
		end)
		for round = 1, D.Rounds do
			if not (a and b and Common.present(a) and Common.present(b)) or hp[a.UserId] <= 0 or hp[b.UserId] <= 0 then
				break
			end
			ctx.status(string.format("Round %d of %d: first right answer strikes!", round, D.Rounds))
			local got: { [Player]: QuizRound.Answer? } = {}
			local done = 0
			for _, p in { a, b } do
				task.spawn(function()
					local q = qs[p] and qs[p][round]
					if q then
						got[p] = Questions.ask(ctx.sendTo, p, q, D.AnswerSeconds, "Duel", round, D.Rounds)
					end
					done += 1
				end)
			end
			local started = os.clock()
			while done < 2 and os.clock() - started < D.AnswerSeconds + 2 do
				task.wait(0.1)
			end
			local function answerOf(p: Player): Rules.DuelAnswer
				local x = got[p]
				if x then
					table.insert(answers[p], x)
				end
				local right = x ~= nil and x.choice == x.question.correct
				if right then
					rights[p.UserId] += 1
				end
				return { id = p.UserId, right = right, ms = if x and x.ms then x.ms else D.AnswerSeconds * 1000 }
			end
			local strikes = Rules.duelStrikes(answerOf(a), answerOf(b), D.SlowStrike)
			local byId = { [a.UserId] = a, [b.UserId] = b }
			if #strikes == 0 then
				ctx.status("No right answers: no strikes this round.")
			end
			for _, s in strikes do
				local dmg = power[s.from] * s.power
				hp[s.to] = math.max(0, hp[s.to] - dmg)
				strikeFx(byId[s.from], byId[s.to], tier[s.from] == 3)
				SoundKit.hit(byId[s.to].Character, dmg, D.Strike * Config.Edges.fight[3].Damage)
				ctx.status(string.format("%s strikes%s for %d!", byId[s.from].DisplayName, if s.power < 1 then " (slower)" else "", math.floor(dmg + 0.5)))
				task.wait(0.6)
			end
			-- who won the round, to each of them
			for id, name in SoundKit.duelRound(strikes, a.UserId, b.UserId) do
				local who = byId[id]
				if who then
					Common.sfx(ctx, name, who)
				end
			end
			redraw()
			if hp[a.UserId] <= 0 or hp[b.UserId] <= 0 then
				break
			end
			task.wait(1.2)
		end

		running = false
		pushes.stop()

		-- ranking: more health left (share of their maximum) wins; equal = draw
		local ranking: { { number } } = {}
		if a and b then
			local sa, sb = hp[a.UserId] / max[a.UserId], hp[b.UserId] / max[b.UserId]
			if not Common.present(b) or sa > sb + 1e-6 then
				ranking = { { a.UserId }, { b.UserId } }
			elseif not Common.present(a) or sb > sa + 1e-6 then
				ranking = { { b.UserId }, { a.UserId } }
			else
				ranking = { { a.UserId, b.UserId } }
			end
			-- the website's duel results: it pays the result only (a counted win 20 XP, a draw 10, a loss 0); the right
			-- answers earn their XP through quiz_answers below (same match_id), so nothing is paid twice
			if Api.canUse("duel_result") then
				local list: { { [string]: any } } = {}
				for _, p in { a, b } do
					local row: { [string]: any } = { roblox_id = p.UserId, right = rights[p.UserId], health_left = math.floor(hp[p.UserId] + 0.5), won = #ranking == 2 and ranking[1][1] == p.UserId }
					table.insert(list, row)
				end
				task.spawn(Api.duelResult, ctx.matchId, list)
			end
		end
		Questions.report(ctx.matchId, answers, "duel_arena")
		for _, g in guis do
			if g then
				g:Destroy()
			end
		end
		ring:Destroy()
		return ranking
	end,
}

return Game
