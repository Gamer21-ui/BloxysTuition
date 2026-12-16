--!strict
-- The tutor's live quiz in the hub (Config.Events.LiveQuiz), started by EventService a few seconds after the tutor
-- presses Start live quiz in Tutor HQ (once per press on each server). Everyone on the server who isn't in a match, a queue or on the 1v1 pad answers the same number of
-- questions at the same time, where they stand (each from their own subjects, mistakes due first, general ones if
-- the website has none). Right answers are checked on the server and go to the website like any question round's
-- (quiz_answers: its XP, which the website doubles itself in exam week, and its Mistakes page). Then the top three on the server are shown.
-- No tokens, coins or Robux: the reward is the website's XP and the glory.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local EventRules = require(ReplicatedStorage.Shared.EventRules)
local Remotes = require(script.Parent.Remotes)
local State = require(script.Parent.State)
local MiniGameService = require(script.Parent.MiniGameService)
local QuizRound = require(script.Parent.Parent.MiniGames.QuizRound)
local Questions = require(script.Parent.Parent.MiniGames.Questions)

local LiveQuizService = {}

local isRunning = false

function LiveQuizService.running(): boolean
	return isRunning
end

local function toastAll(text: string, kind: string)
	for _, p in Players:GetPlayers() do
		Remotes.toast(p, text, kind)
	end
end

function LiveQuizService.run(at: number)
	if isRunning then
		return
	end
	isRunning = true
	for _, p in Players:GetPlayers() do
		State.push(p) -- "LIVE QUIZ NOW" on the screens
	end
	local L = Config.Events.LiveQuiz
	local ok, err = pcall(function()
		local players: { Player } = {}
		for _, p in Players:GetPlayers() do
			if not MiniGameService.busy(p) then
				table.insert(players, p)
				p:SetAttribute("InLiveQuiz", true)
			end
		end
		if #players == 0 then
			return
		end
		for _, p in players do
			Remotes.fire(p, "Match", "sfx", { name = "LiveQuiz" })
			Remotes.toast(p, string.format("The live quiz starts now: %d questions, right where you stand!", L.Questions), "good")
		end
		local qs = Questions.forPlayers(players, L.Questions)
		local answers: { [Player]: { QuizRound.Answer } } = {}
		local right: { [Player]: number } = {}
		local ms: { [Player]: number } = {}
		for _, p in players do
			answers[p], right[p], ms[p] = {}, 0, 0
		end
		local function inQuiz(p: Player): boolean
			return p.Parent == Players and not MiniGameService.inMatch(p)
		end
		for i = 1, L.Questions do
			local asked: { [Player]: string } = {}
			for _, p in players do
				local q = qs[p] and qs[p][i]
				if q and inQuiz(p) then
					asked[p] = q.id
					QuizRound.ask(p, q)
					Remotes.fire(p, "Match", "quiz", Questions.card(q, i, L.Questions, L.AnswerSeconds, "Live quiz", "Live quiz: right answers count, the fastest wins."))
				end
			end
			local started = os.clock()
			while os.clock() - started < L.AnswerSeconds do
				local all = true
				for p in asked do
					if inQuiz(p) and not QuizRound.answered(p) then
						all = false
					end
				end
				if all then
					break
				end
				task.wait(0.2)
			end
			for p, id in asked do
				local a = QuizRound.close(p, id)
				if a then
					table.insert(answers[p], a)
					local good = a.choice == a.question.correct
					if good then
						right[p] += 1
					end
					ms[p] += if a.choice ~= nil and a.ms then a.ms else L.AnswerSeconds * 1000
					if p.Parent == Players then
						Remotes.fire(p, "Match", "quizResult", { id = a.question.id, right = good, correct = a.question.correct, explanation = a.question.explanation, total = right[p] })
					end
				else
					ms[p] += L.AnswerSeconds * 1000
				end
			end
			task.wait(L.ShowAnswerSeconds)
		end

		-- the answers go to the website (XP for right ones, the Mistakes page as "Roblox: live_quiz")
		local matchId = string.format("live_%d_%s", at, string.sub(string.gsub(HttpService:GenerateGUID(false), "-", ""), 1, 8))
		Questions.report(matchId, answers, "live_quiz")

		-- the top three on this server, and everyone's own score
		local rows = {}
		local byId: { [number]: Player } = {}
		for _, p in players do
			if #answers[p] > 0 then
				table.insert(rows, { id = p.UserId, right = right[p], ms = ms[p] })
				byId[p.UserId] = p
			end
		end
		local ranked = EventRules.rank(rows)
		local top = {}
		for i = 1, math.min(3, #ranked) do
			local p = byId[ranked[i].id]
			table.insert(top, string.format("%d. %s (%d/%d)", i, if p then p.DisplayName else "?", ranked[i].right, L.Questions))
		end
		if #top > 0 then
			toastAll("Live quiz results: " .. table.concat(top, "   "), "good")
		end
		for _, p in players do
			if p.Parent == Players and #answers[p] > 0 then
				Remotes.toast(p, string.format("You got %d of %d right in the live quiz.", right[p], L.Questions), if right[p] > 0 then "good" else "info")
			end
		end
	end)
	for _, p in Players:GetPlayers() do
		p:SetAttribute("InLiveQuiz", nil)
	end
	isRunning = false
	if not ok then
		warn("[LiveQuiz] " .. tostring(err))
	end
end

return LiveQuizService
