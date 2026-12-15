--!strict
-- Phase 8: revision questions that cut the running build's timer (API v4 "speedup_questions" and "speedup").
--   * The server fetches the questions and keeps the right answers; players only ever get prompts and options.
--   * Each answer goes to the website, which checks it itself and answers with the build's TOTAL cut so far
--     (10% of the build's time per right answer, never more than half). TycoonService.applyCut sets that total.
--   * No XP, coins or tokens here: the reward is the shorter timer. O/AS/A Level questions only (the website picks).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Catalog = require(ReplicatedStorage.Shared.TycoonCatalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Api = require(script.Parent.Api)
local Profiles = require(script.Parent.Profiles)
local Remotes = require(script.Parent.Remotes)
local TycoonService = require(script.Parent.TycoonService)

local SpeedupService = {}

local COUNT = 3 -- questions per round

type Round = { buildId: string, upgradeId: string, questions: { [string]: Api.SpeedupQuestion }, answered: { [string]: boolean } }
local rounds: { [Player]: Round } = {}

local function maxCut(duration: number): number
	return math.floor(duration * Config.Tycoon.MaxTimerCut)
end

local function fetchRound(player: Player): { [string]: any }
	if not Profiles.get(player).balance.linked then
		return { ok = false, message = "Link your account first." }
	end
	local b, buildId = TycoonService.runningBuild(player)
	if not b or not buildId then
		return { ok = false, message = "Nothing is being built right now." }
	end
	if b.cut >= maxCut(b.duration) then
		return { ok = false, message = "This build is already as fast as it can get (half its time)." }
	end
	local r, list = Api.speedupQuestions(player.UserId, COUNT)
	if not r.ok or not list then
		return { ok = false, message = r.error or "Couldn't get questions. Try again in a moment." }
	end
	if #list == 0 then
		return { ok = false, message = "Nothing to revise right now. Check back after your next lesson." }
	end
	local round: Round = { buildId = buildId, upgradeId = b.id, questions = {}, answered = {} }
	local forClient = {}
	for _, q in list do
		round.questions[q.id] = q
		table.insert(forClient, { id = q.id, prompt = q.prompt, options = q.options, topic = q.topic, fromTutor = q.kind == "revision" })
	end
	rounds[player] = round
	return {
		ok = true,
		build = Catalog.ById[b.id].name,
		questions = forClient, -- never the right answers
		cut = b.cut,
		maxCut = maxCut(b.duration),
		perRight = math.floor(b.duration * 0.1),
	}
end

local function answer(player: Player, questionId: any, choice: any): { [string]: any }
	local round = rounds[player]
	local q = round and type(questionId) == "string" and round.questions[questionId] or nil
	if not round or not q then
		return { ok = false, message = "That question has expired. Open revision again." }
	end
	if round.answered[q.id] then
		return { ok = false, message = "Already answered." }
	end
	if choice ~= nil and (type(choice) ~= "number" or choice % 1 ~= 0 or choice < 0 or choice >= #q.options) then
		return { ok = false, message = "Pick one of the answers." }
	end
	local b, buildId = TycoonService.runningBuild(player)
	if not b or buildId ~= round.buildId then
		rounds[player] = nil
		return { ok = false, message = "That build has finished." }
	end
	local r, total = Api.speedup(player.UserId, round.buildId, b.duration, { { question_id = q.id, choice = choice } })
	if not r.ok or not total then
		return { ok = false, message = r.error or "Couldn't send your answer. Try again." }
	end
	round.answered[q.id] = true
	local applied = TycoonService.applyCut(player, round.upgradeId, total)
	local right = choice == q.correct
	if applied > 0 then
		Remotes.toast(player, string.format("%s: %s faster!", Catalog.ById[round.upgradeId].name, Format.duration(applied)), "good")
	end
	return {
		ok = true,
		right = right,
		correct = q.correct, -- shown only now that they've answered
		explanation = q.explanation,
		cut = math.min(total, maxCut(b.duration)),
		maxCut = maxCut(b.duration),
		applied = applied,
	}
end

function SpeedupService.start()
	Remotes.handle("SpeedupQuestions", 8, function(player)
		local result: { [string]: any } = { ok = false, message = "Please wait..." }
		Profiles.withLock(player, "speedup", function()
			result = fetchRound(player)
		end)
		return result
	end)
	Remotes.handle("SpeedupAnswer", 30, function(player, questionId: any, choice: any)
		local result: { [string]: any } = { ok = false, message = "Please wait..." }
		Profiles.withLock(player, "speedup", function()
			result = answer(player, questionId, choice)
		end)
		return result
	end)
	Players.PlayerRemoving:Connect(function(player)
		rounds[player] = nil
	end)
end

return SpeedupService
