--!strict
-- Mistakes come back (no Roblox needed, so it's tested in tests/run.luau). A question a student answers wrong in a
-- question round is saved with the day it comes back (Config.Mistakes.ReturnAfterDays later). From then on it is
-- asked again, before their other questions, until they get it right; wrong again = it comes back again later.
-- The saved list is kept short (Config.Mistakes.Keep): the oldest mistakes go first.
local Config = require(script.Parent.Config)
local QuestionPick = require(script.Parent.QuestionPick)

local MistakeRules = {}

export type Entry = {
	q: QuestionPick.Question, -- the whole question (with its answer: kept on the server only)
	wrongAt: number, -- unix seconds of the last wrong answer
	dueAt: number, -- when it may come back
	misses: number, -- how many times it was answered wrong
}

local DAY = 86400

local function trim(s: any, n: number): string?
	if type(s) ~= "string" then
		return nil
	end
	return string.sub(s, 1, n)
end

-- only what a question needs, cut to sensible lengths (a DataStore key holds at most 4 MB; this stays tiny)
function MistakeRules.slim(q: QuestionPick.Question): QuestionPick.Question
	local options = {}
	for i, o in q.options do
		options[i] = string.sub(tostring(o), 1, 200)
	end
	return {
		id = string.sub(q.id, 1, 80),
		prompt = string.sub(q.prompt, 1, 600),
		options = options,
		correct = q.correct,
		explanation = trim(q.explanation, 400),
		topic = trim(q.topic, 80),
		course = trim(q.course, 80),
		number = trim(q.number, 10),
		fromSite = q.fromSite == true,
	}
end

-- a saved list as read back from the DataStore: anything broken is dropped
function MistakeRules.clean(raw: any): { Entry }
	local out: { Entry } = {}
	if type(raw) ~= "table" then
		return out
	end
	for _, e in raw do
		if type(e) == "table" and QuestionPick.usable(e.q) and type(e.dueAt) == "number" and type(e.wrongAt) == "number" then
			table.insert(out, { q = e.q, wrongAt = e.wrongAt, dueAt = e.dueAt, misses = if type(e.misses) == "number" then e.misses else 1 })
		end
	end
	return out
end

-- a wrong answer: saved (or, if it was saved already, back again ReturnAfterDays from now)
function MistakeRules.wrong(list: { Entry }, q: QuestionPick.Question, now: number): { Entry }
	local out = table.clone(list)
	local due = now + Config.Mistakes.ReturnAfterDays * DAY
	for i, e in out do
		if e.q.id == q.id then
			out[i] = { q = MistakeRules.slim(q), wrongAt = now, dueAt = due, misses = e.misses + 1 }
			return out
		end
	end
	table.insert(out, { q = MistakeRules.slim(q), wrongAt = now, dueAt = due, misses = 1 })
	-- too many: the oldest mistakes go first
	if #out > Config.Mistakes.Keep then
		table.sort(out, function(x: Entry, y: Entry): boolean
			return x.wrongAt > y.wrongAt
		end)
		while #out > Config.Mistakes.Keep do
			table.remove(out)
		end
	end
	return out
end

-- a right answer: off the list. Returns the new list and whether it was on it.
function MistakeRules.right(list: { Entry }, id: string): ({ Entry }, boolean)
	local out: { Entry } = {}
	local found = false
	for _, e in list do
		if e.q.id == id then
			found = true
		else
			table.insert(out, e)
		end
	end
	return out, found
end

-- how many returning mistakes a round of `count` questions may hold: at most PerRound, and at most half the round
-- (rounded up, so a one-question round can be a returning mistake)
function MistakeRules.room(count: number): number
	return math.max(0, math.min(Config.Mistakes.PerRound, math.ceil(count / 2)))
end

-- the mistakes that are due now (the longest waiting first), at most `max`. keep (optional) leaves out the ones
-- that don't fit, e.g. outside the 1v1 pad's subjects.
function MistakeRules.due(list: { Entry }, now: number, max: number, keep: ((QuestionPick.Question) -> boolean)?): { QuestionPick.Question }
	local ready: { Entry } = {}
	for _, e in list do
		if e.dueAt <= now and (keep == nil or keep(e.q)) then
			table.insert(ready, e)
		end
	end
	table.sort(ready, function(x: Entry, y: Entry): boolean
		return x.dueAt < y.dueAt
	end)
	local out: { QuestionPick.Question } = {}
	for i = 1, math.min(max, #ready) do
		table.insert(out, ready[i].q)
	end
	return out
end

return MistakeRules
