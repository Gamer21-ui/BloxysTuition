--!strict
-- Choosing a player's questions for a mini-game (no Roblox needed, so it's tested in tests/run.luau).
-- Sources in order (their own revision questions, then their subjects' bank, then general questions); the first
-- `count` usable ones win. A question is usable with an id, a prompt, 2-6 options and a right answer among them.
local QuestionPick = {}

export type Question = {
	id: string,
	prompt: string,
	options: { string },
	correct: number, -- 0-based; never sent to a client
	explanation: string?,
	topic: string?,
	course: string?, -- "O Level Computer Science" (website questions), for Scope.matches
	number: string?, -- the chapter number ("12")
	fromSite: boolean, -- from the website (its answers can go back to it)
	again: boolean?, -- a question they got wrong before, back again (MistakeService)
}

function QuestionPick.usable(q: any): boolean
	return type(q) == "table"
		and type(q.id) == "string"
		and q.id ~= ""
		and type(q.prompt) == "string"
		and type(q.options) == "table"
		and #q.options >= 2
		and #q.options <= 6
		and type(q.correct) == "number"
		and q.correct % 1 == 0
		and q.correct >= 0
		and q.correct < #q.options
end

function QuestionPick.pick(sources: { { Question } }, count: number): { Question }
	local list: { Question } = {}
	local seen: { [string]: boolean } = {}
	for _, source in sources do
		for _, q in source do
			if #list >= count then
				return list
			end
			if QuestionPick.usable(q) and not seen[q.id] then
				seen[q.id] = true
				table.insert(list, q)
			end
		end
	end
	return list
end

-- the website's "questions" answer (a list, or { questions = list }) as Questions
function QuestionPick.fromBank(data: any): { Question }
	local raw = if type(data) == "table" and type(data.questions) == "table" then data.questions else data
	local out: { Question } = {}
	if type(raw) ~= "table" then
		return out
	end
	for _, q in raw do
		if type(q) == "table" and type(q.options) == "table" then
			local options = {}
			for _, o in q.options do
				table.insert(options, if type(o) == "table" and o.text ~= nil then tostring(o.text) else tostring(o))
			end
			local c = tonumber(q.correct)
			local item = {
				id = tostring(q.id),
				prompt = tostring(q.prompt),
				options = options,
				correct = if c then c else -1,
				explanation = if type(q.explanation) == "string" then q.explanation else nil,
				topic = if type(q.chapter) == "string" then q.chapter elseif type(q.topic) == "string" then q.topic else nil,
				course = if type(q.course) == "string" then q.course else nil,
				number = if q.number ~= nil then tostring(q.number) else nil,
				fromSite = true,
			}
			if QuestionPick.usable(item) then
				table.insert(out, item)
			end
		end
	end
	return out
end

return QuestionPick
