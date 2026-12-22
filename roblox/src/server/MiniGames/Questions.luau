--!strict
-- Questions for a match. Every player always gets their questions: general ones (QuizFallback) are ready at once,
-- and the player's own from the website (their tutor's revision questions, then their subjects' bank) take their
-- place if the website answers within Questions.WaitSeconds. One quick try each, no retries: players are waiting.
-- In test mode (no API key, Studio) the fake website answers with sample questions for linked test accounts.
-- With a scope (the 1v1 pad: some subjects or chapters, Scope.luau) only questions inside it count; the website
-- filters them once it can (API v7), and the game checks each one itself either way. General questions fill the rest.
-- Mistakes come back: questions a player got wrong a few days ago (MistakeService, Config.Mistakes) go first.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local QuestionPick = require(ReplicatedStorage.Shared.QuestionPick)
local Scope = require(ReplicatedStorage.Shared.Scope)
local Api = require(ServerScriptService.Server.Services.Api)
local Fallback = require(script.Parent.QuizFallback)
local MistakeService = require(ServerScriptService.Server.Services.MistakeService)
local MistakeRules = require(ReplicatedStorage.Shared.MistakeRules)
local QuizRound = require(script.Parent.QuizRound)

local Questions = {}

Questions.WaitSeconds = 5

local function general(): { QuestionPick.Question }
	local out: { QuestionPick.Question } = {}
	for _, q in Fallback do
		table.insert(out, { id = q.id, prompt = q.prompt, options = q.options, correct = q.correct, explanation = q.explanation, topic = q.topic, fromSite = false })
	end
	for i = #out, 2, -1 do
		local j = math.random(1, i)
		out[i], out[j] = out[j], out[i]
	end
	return out
end

local function inScope(list: { QuestionPick.Question }, scope: Scope.Scope?): { QuestionPick.Question }
	if not scope or Scope.isAll(scope) then
		return list
	end
	local out = {}
	for _, q in list do
		if Scope.matches(scope, q.course, q.number) then
			table.insert(out, q)
		end
	end
	return out
end

local function fromSite(player: Player, count: number, scope: Scope.Scope?): { QuestionPick.Question }
	local narrow = scope ~= nil and not Scope.isAll(scope)
	local own: { QuestionPick.Question } = {}
	local ok, r, list = pcall(Api.speedupQuestions, player.UserId, count, true)
	if ok and r.ok and list then
		for _, q in list do
			table.insert(own, { id = q.id, prompt = q.prompt, options = q.options, correct = q.correct, explanation = q.explanation, topic = q.topic, course = q.course, fromSite = true })
		end
	end
	own = inScope(own, scope) -- revision questions have no chapter number: they only fit a whole subject
	local bank: { QuestionPick.Question } = {}
	if #own < count then
		-- with a scope and a website that can't filter yet, ask for more and keep the ones inside it
		local ask = if narrow and not Api.canUse("question_scope") then 20 else count
		local tries = if narrow and not Api.canUse("question_scope") then 2 else 1
		for _ = 1, tries do
			local okBank, rBank = pcall(Api.questions, player.UserId, ask, true, if narrow then Scope.toApi(scope :: Scope.Scope) else nil)
			if okBank and rBank.ok then
				for _, q in inScope(QuestionPick.fromBank(rBank.data), scope) do
					table.insert(bank, q)
				end
			end
			if #own + #bank >= count then
				break
			end
		end
	end
	return QuestionPick.pick({ own, bank }, count)
end

-- what the player's question card shows (never the right answer)
function Questions.card(q: QuestionPick.Question, index: number, of: number, seconds: number, label: string, hint: string?): { [string]: any }
	return { id = q.id, index = index, of = of, prompt = q.prompt, options = q.options, topic = q.topic, seconds = seconds, game = label, again = q.again, hint = hint }
end

-- Ask one player one question and wait for their answer (or the time). Shows it on their question card with
-- `label` as the title; shows right or wrong after. Returns the answer, nil if they left.
function Questions.ask(send: (Player, string, any) -> (), player: Player, q: QuestionPick.Question, seconds: number, label: string, index: number, of: number, hint: string?): QuizRound.Answer?
	QuizRound.ask(player, q)
	send(player, "quiz", Questions.card(q, index, of, seconds, label, hint))
	local started = os.clock()
	while os.clock() - started < seconds and player.Parent ~= nil and not QuizRound.answered(player) do
		task.wait(0.1)
	end
	local a = QuizRound.close(player)
	if a and player.Parent ~= nil then
		send(player, "quizResult", { id = q.id, right = a.choice == q.correct, correct = q.correct, explanation = q.explanation })
	end
	return a
end

-- the website's questions in these answers go back to it (quiz_answers: 5 XP a right one, the Mistakes page
-- labelled with `game`: quiz_battle, obby, duel_arena, ...). At most 60 a call (Api.quizAnswers splits them).
function Questions.report(matchId: string, answers: { [Player]: { QuizRound.Answer } }, game: string?)
	if not Api.canUse("quiz_answers") then
		return
	end
	for p, list in answers do
		local out = {}
		for _, a in list do
			if a.question.fromSite then
				table.insert(out, { question_id = a.question.id, choice = a.choice, ms = a.ms })
			end
		end
		if #out > 0 then
			task.spawn(Api.quizAnswers, p.UserId, matchId, out, game)
		end
	end
end

-- count questions for each player (always count of them, unless a player left)
-- scope (optional): the match's subjects / chapters (the 1v1 pad); nil = each student's own subjects
function Questions.forPlayers(players: { Player }, count: number, scope: Scope.Scope?): { [Player]: { QuestionPick.Question } }
	local site: { [Player]: { QuestionPick.Question } } = {}
	local back: { [Player]: { QuestionPick.Question } } = {}
	for _, p in players do
		task.spawn(function()
			-- mistakes due first (Config.Mistakes), then their own questions from the website
			local okBack, due = pcall(MistakeService.due, p, MistakeRules.room(count), function(q: QuestionPick.Question): boolean
				return #inScope({ q }, scope) == 1
			end)
			back[p] = if okBack then due else {}
			local ok, list = pcall(fromSite, p, count, scope)
			site[p] = if ok then list else {}
		end)
	end
	local started = os.clock()
	while os.clock() - started < Questions.WaitSeconds do
		local all = true
		for _, p in players do
			if not site[p] and p.Parent ~= nil then
				all = false
			end
		end
		if all then
			break
		end
		task.wait(0.1)
	end
	local out: { [Player]: { QuestionPick.Question } } = {}
	for _, p in players do
		local mine = site[p] or {}
		local again = back[p] or {}
		out[p] = QuestionPick.pick({ again, mine, general() }, count)
		local shown = math.min(#again, count)
		print(string.format("[MiniGames] %s: %d mistake(s) back, %d question(s) from the website, %d general%s", p.Name, shown,
			math.min(#mine, count - shown), math.max(0, count - shown - #mine), if site[p] == nil then " (the website was too slow)" else ""))
	end
	return out
end

return Questions
