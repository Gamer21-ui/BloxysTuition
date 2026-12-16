--!strict
-- Mistakes come back (Shared/MistakeRules, Config.Mistakes): every answer in a question round passes through here
-- (QuizRound.close). A wrong answer is saved and comes back in a later question round ReturnAfterDays later, before
-- the player's other questions, until they get it right. Kept per student in the DataStore "Mistakes_v1" (memory
-- only when DataStores aren't available, e.g. Studio without API access). Writes are grouped: a few seconds after
-- the last answer, or when the player leaves.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MistakeRules = require(ReplicatedStorage.Shared.MistakeRules)
local QuestionPick = require(ReplicatedStorage.Shared.QuestionPick)
local Store = require(script.Parent.Store)

local MistakeService = {}

local STORE = "Mistakes_v1"
local FLUSH_AFTER = 5

type Op = { right: boolean, q: QuestionPick.Question, at: number }

local cache: { [number]: { MistakeRules.Entry } } = {}
local loading: { [number]: boolean } = {}
local pending: { [number]: { Op } } = {}
local flushing: { [number]: boolean } = {}

local function key(userId: number): string
	return "u" .. userId
end

local function applyOps(list: { MistakeRules.Entry }, ops: { Op }): { MistakeRules.Entry }
	local out = list
	for _, op in ops do
		if op.right then
			out = MistakeRules.right(out, op.q.id)
		else
			out = MistakeRules.wrong(out, op.q, op.at)
		end
	end
	return out
end

-- the player's saved mistakes (read once per server; waits for the read)
function MistakeService.load(userId: number): { MistakeRules.Entry }
	if cache[userId] then
		return cache[userId]
	end
	if loading[userId] then
		local started = os.clock()
		while loading[userId] and os.clock() - started < 10 do
			task.wait(0.1)
		end
		return cache[userId] or {}
	end
	loading[userId] = true
	local ok, raw = Store.get(STORE, key(userId))
	local list = if ok then MistakeRules.clean(raw) else {}
	-- answers given while it was loading go on top
	cache[userId] = applyOps(list, pending[userId] or {})
	loading[userId] = nil
	return cache[userId]
end

local function flush(userId: number)
	local ops = pending[userId]
	if not ops or #ops == 0 or flushing[userId] then
		return
	end
	pending[userId] = nil
	flushing[userId] = true
	-- merged with whatever is stored now (another server may have saved since)
	local ok, saved = Store.update(STORE, key(userId), function(old)
		return applyOps(MistakeRules.clean(old), ops)
	end)
	if ok and saved then
		cache[userId] = applyOps(MistakeRules.clean(saved), pending[userId] or {})
	end
	flushing[userId] = nil
	if pending[userId] and #pending[userId] > 0 then
		task.delay(FLUSH_AFTER, flush, userId) -- answers that came in while it was saving
	end
end

-- an answer in a question round: wrong = saved to come back, right = off the list. No answer in time isn't a
-- mistake (they may just have been slow).
function MistakeService.answered(player: Player, q: QuestionPick.Question, choice: number?)
	if choice == nil or not QuestionPick.usable(q) then
		return
	end
	local userId = player.UserId
	local right = choice == q.correct
	local list = cache[userId]
	if right and list then
		local on = false
		for _, e in list do
			if e.q.id == q.id then
				on = true
			end
		end
		if not on then
			return -- right, and never a mistake: nothing to save
		end
	end
	local op: Op = { right = right, q = q, at = os.time() }
	pending[userId] = pending[userId] or {}
	table.insert(pending[userId], op)
	if list then
		cache[userId] = applyOps(list, { op })
	end
	if #pending[userId] == 1 then
		task.delay(FLUSH_AFTER, flush, userId)
	end
end

-- the mistakes due for this player now, at most `max` (keep: only questions that fit, e.g. the pad's scope).
-- Each comes back marked `again`, so the question card can say so.
function MistakeService.due(player: Player, max: number, keep: ((QuestionPick.Question) -> boolean)?): { QuestionPick.Question }
	if max <= 0 then
		return {}
	end
	local out = {}
	for _, q in MistakeRules.due(MistakeService.load(player.UserId), os.time(), max, keep) do
		local copy = table.clone(q)
		copy.again = true
		table.insert(out, copy)
	end
	return out
end

function MistakeService.start()
	Players.PlayerRemoving:Connect(function(player)
		local userId = player.UserId
		task.spawn(function()
			flush(userId)
			cache[userId] = nil
		end)
	end)
	game:BindToClose(function()
		for userId in pending do
			task.spawn(flush, userId)
		end
		task.wait(2)
	end)
end

return MistakeService
