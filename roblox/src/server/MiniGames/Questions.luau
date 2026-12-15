--!strict
-- Questions for a match. Every player always gets their questions: general ones (QuizFallback) are ready at once,
-- and the player's own from the website (their tutor's revision questions, then their subjects' bank) take their
-- place if the website answers within Questions.WaitSeconds. One quick try each, no retries: players are waiting.
-- In test mode (no API key, Studio) the fake website answers with sample questions for linked test accounts.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local QuestionPick = require(ReplicatedStorage.Shared.QuestionPick)
local Api = require(ServerScriptService.Server.Services.Api)
local Fallback = require(script.Parent.QuizFallback)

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

local function fromSite(player: Player, count: number): { QuestionPick.Question }
	local own: { QuestionPick.Question } = {}
	local ok, r, list = pcall(Api.speedupQuestions, player.UserId, count, true)
	if ok and r.ok and list then
		for _, q in list do
			table.insert(own, { id = q.id, prompt = q.prompt, options = q.options, correct = q.correct, explanation = q.explanation, topic = q.topic, fromSite = true })
		end
	end
	local bank: { QuestionPick.Question } = {}
	if #own < count then
		local okBank, rBank = pcall(Api.questions, player.UserId, count, true)
		if okBank and rBank.ok then
			bank = QuestionPick.fromBank(rBank.data)
		end
	end
	return QuestionPick.pick({ own, bank }, count)
end

-- count questions for each player (always count of them, unless a player left)
function Questions.forPlayers(players: { Player }, count: number): { [Player]: { QuestionPick.Question } }
	local site: { [Player]: { QuestionPick.Question } } = {}
	for _, p in players do
		task.spawn(function()
			local ok, list = pcall(fromSite, p, count)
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
		out[p] = QuestionPick.pick({ mine, general() }, count)
		print(string.format("[MiniGames] %s: %d question(s) from the website, %d general%s", p.Name, #mine, count - math.min(#mine, count),
			if site[p] == nil then " (the website was too slow)" else ""))
	end
	return out
end

return Questions
