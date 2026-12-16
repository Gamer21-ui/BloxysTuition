--!strict
-- Quiz Battle's question rounds: which question each player is on and what they answered.
-- The right answers never leave the server; a player can answer each question once, while it is open.
local QuestionPick = require(game:GetService("ReplicatedStorage").Shared.QuestionPick)
local MistakeService = require(game:GetService("ServerScriptService").Server.Services.MistakeService)

local QuizRound = {}

export type Question = QuestionPick.Question
export type Answer = { question: Question, choice: number?, ms: number? }

type Open = { question: Question, openedAt: number, answer: number?, ms: number? }
local open: { [Player]: Open } = {}

-- show this question to the player (the caller sends it to their screen)
function QuizRound.ask(player: Player, q: Question)
	open[player] = { question = q, openedAt = os.clock() }
end

-- the QuizAnswer remote: only the open question, only once, only a real option
function QuizRound.answer(player: Player, questionId: any, choice: any): { [string]: any }
	local o = open[player]
	if not o or o.question.id ~= questionId then
		return { ok = false, message = "Too late for that one." }
	end
	if o.answer ~= nil then
		return { ok = false, message = "Already answered." }
	end
	if type(choice) ~= "number" or choice % 1 ~= 0 or choice < 0 or choice >= #o.question.options then
		return { ok = false, message = "Pick one of the answers." }
	end
	o.answer = choice
	o.ms = math.floor((os.clock() - o.openedAt) * 1000)
	return { ok = true }
end

function QuizRound.answered(player: Player): boolean
	local o = open[player]
	return o ~= nil and o.answer ~= nil
end

-- close the player's question: what they chose (nil = no answer in time). expectId (optional): only if that
-- question is still the open one (the hub's live quiz, so it never closes a match's question)
function QuizRound.close(player: Player, expectId: string?): Answer?
	local o = open[player]
	if not o or (expectId ~= nil and o.question.id ~= expectId) then
		return nil
	end
	open[player] = nil
	-- wrong answers come back in a later question round; a right one takes it off the list (MistakeService)
	MistakeService.answered(player, o.question, o.answer)
	return { question = o.question, choice = o.answer, ms = o.ms }
end

return QuizRound
