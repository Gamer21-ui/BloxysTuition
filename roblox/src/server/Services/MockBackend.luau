--!strict
-- A fake website (API v2 shapes), used only in Studio when no API key is set, so the whole game can be tried
-- before the real API is live. It forgets everything when the test session stops.
--
-- Link codes it accepts:  ABC234 (O Level student)   ASYEAR (AS Level student, past the one-year milestone)
--                         FAST22 (A Level student: fast track, hidden from the leaderboards)
-- Change the starting numbers below to try other situations.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BoostRules = require(ReplicatedStorage.Shared.BoostRules)
local Config = require(ReplicatedStorage.Shared.Config)
local Mini = require(ReplicatedStorage.Shared.MiniGameRules)

local MockBackend = {}

local START = {
	coins = 9000, -- enough to try every upgrade
	tokens = 60,
	weeksEnrolled = 57, -- every stage open; set to 0 to see the week-gates
}

local CODES = {
	ABC234 = "O",
	ASYEAR = "AS",
	FAST22 = "A",
}

type Account = { coins: number, tokens: number, tier: string, weeks: number, name: string, daily: Mini.Daily, xp: number, weekXp: number }
local accounts: { [number]: Account } = {}
local seenRequests: { [string]: { [string]: any } } = {}

local speedups: { [string]: { seconds: number, right: number, answered: { [string]: boolean } } } = {}

type MockMatch = { mode: string, status: string, players: { { [string]: any } }, paid: { [number]: boolean } }
local matches: { [string]: MockMatch } = {}

local function refuse(status: number, code: string, message: string): (boolean, number, { [string]: any })
	return false, status, { ok = false, error = code, message = message }
end

local function profile(id: number): { [string]: any }
	local a = accounts[id]
	if not a then
		return { linked = false }
	end
	return {
		linked = true,
		name = a.name,
		role = "student",
		tier = a.tier,
		coins = a.coins,
		tokens = a.tokens,
		weeks_enrolled = a.weeks,
		xp_boost = 1,
		xp = a.xp,
		week_xp = a.weekXp, -- PROPOSED field (the weekly leaderboard)
		title = "Rising Star (test)",
		-- a fake website theme, so "My website theme" can be tried in Studio
		theme = { name = "Sunset (test)", background = "#1A0F14", surface = "#2A1820", accent = "#FF8A3D", text = "#FFE9DC" },
	}
end

local function once(requestId: any, fn: () -> (boolean, number, { [string]: any })): (boolean, number, { [string]: any })
	if type(requestId) ~= "string" then
		return refuse(400, "bad_request", "request_id is missing")
	end
	local prev = seenRequests[requestId]
	if prev then
		local copy = table.clone(prev)
		copy.duplicate = true
		return true, 200, copy
	end
	local ok, status, data = fn()
	if ok then
		seenRequests[requestId] = data
	end
	return ok, status, data
end

local function matchState(id: string, m: MockMatch, extra: { [string]: any }?): { [string]: any }
	local pot = 0
	for _ in m.paid do
		pot += Config.MiniGames.EntryTokens
	end
	local players = {}
	for _, p in m.players do
		local row = table.clone(p)
		local a = accounts[p.roblox_id]
		row.tokens = if a then a.tokens else nil
		table.insert(players, row)
	end
	local s: { [string]: any } = { ok = true, match_id = id, mode = m.mode, status = m.status, entry = Config.MiniGames.EntryTokens, pot = pot, players = players }
	for k, v in extra or {} do
		s[k] = v
	end
	return s
end

local function minigame(action: string, body: { [string]: any }): (boolean, number, { [string]: any })
	local id = body.match_id
	if type(id) ~= "string" or #id < 4 or #id > 80 then
		return refuse(400, "bad_request", "bad match_id")
	end
	local m = matches[id]
	if action == "minigame_start" then
		if m then
			return true, 200, matchState(id, m, { duplicate = true })
		end
		local mode = body.mode
		local cfg = Config.MiniGames.Modes[mode]
		if not cfg or type(body.players) ~= "table" or #body.players < 2 then
			return refuse(400, "bad_request", "bad mode or players")
		end
		local entrants: { Mini.Entrant } = {}
		for _, p in body.players :: { any } do
			local a = accounts[p.roblox_id]
			table.insert(entrants, {
				userId = p.roblox_id,
				linked = a ~= nil,
				tokens = if a then a.tokens else 0,
				team = p.team,
				daily = if a then a.daily else Mini.newDaily(),
			})
		end
		local paid, reasons = Mini.decidePaid(entrants, mode)
		local rows: { { [string]: any } } = {}
		for _, e in entrants do
			local a = accounts[e.userId]
			if paid[e.userId] and a then
				a.tokens -= Config.MiniGames.EntryTokens
			end
			table.insert(rows, ({
				roblox_id = e.userId, linked = e.linked, team = e.team, for_tokens = paid[e.userId] == true,
				paid = if paid[e.userId] then Config.MiniGames.EntryTokens else 0, reason = reasons[e.userId],
				won = nil, payout = 0, refund = 0,
			} :: any))
		end
		m = { mode = mode, status = "open", players = rows, paid = paid }
		matches[id] = m
		return true, 200, matchState(id, m)
	end
	if not m then
		return false, 200, { ok = false, error = "unknown_match", message = "That match was never started." }
	end
	if m.status ~= "open" then
		return true, 200, matchState(id, m, { duplicate = true })
	end
	if action == "minigame_cancel" then
		m.status = "cancelled"
		for _, row in m.players do
			local a = accounts[row.roblox_id]
			if row.for_tokens and a then
				a.tokens += row.paid
				row.refund = row.paid
			end
		end
		return true, 200, matchState(id, m)
	end
	-- minigame_finish
	local winners: { number } = if type(body.winners) == "table" then body.winners :: any else {}
	local isWinner: { [number]: boolean } = {}
	for _, w in winners do
		isWinner[w] = true
	end
	for w in isWinner do
		local found = false
		for _, row in m.players do
			found = found or row.roblox_id == w
		end
		if not found then
			return false, 200, { ok = false, error = "winner_not_in_match", message = "A winner wasn't in the match." }
		end
	end
	local daily: { [number]: Mini.Daily } = {}
	for _, row in m.players do
		local a = accounts[row.roblox_id]
		daily[row.roblox_id] = if a then a.daily else Mini.newDaily()
	end
	local prize, refund = Mini.payouts(m.mode, winners, m.paid, daily)
	m.status = "finished"
	for _, row in m.players do
		local uid = row.roblox_id
		local a = accounts[uid]
		row.won = if #winners == 0 then nil else isWinner[uid] == true
		row.payout = prize[uid] or 0
		row.refund = refund[uid] or 0
		if a then
			a.tokens += row.payout + row.refund
			local opponents = {}
			for _, o in m.players do
				if o.roblox_id ~= uid and not (m.mode == "team" and o.team == row.team) then
					table.insert(opponents, o.roblox_id)
				end
			end
			Mini.record(a.daily, row.payout, opponents)
		end
	end
	return true, 200, matchState(id, m, { draw = #winners == 0 })
end

function MockBackend.handle(action: string, body: { [string]: any }): (boolean, number, any)
	task.wait(0.2) -- feel like a real network call
	if action == "ping" then
		return true, 200, { ok = true, api = 2, db = 2, mock = true }
	elseif string.sub(action, 1, 9) == "minigame_" then
		return minigame(action, body)
	elseif action == "duel_result" then
		-- PROPOSED action: the website records the duel (both players' right answers, who won); test numbers
		local players = if type(body.players) == "table" then body.players else {}
		if #players ~= 2 then
			return refuse(400, "bad_request", "a duel has 2 players")
		end
		local out = {}
		for _, pl in players do
			local acc = accounts[tonumber(pl.roblox_id) or 0]
			local xp = (tonumber(pl.right) or 0) * 5 + (if pl.won then 20 else 0)
			if acc then
				acc.xp += xp
				acc.weekXp += xp
			end
			table.insert(out, { roblox_id = pl.roblox_id, linked = acc ~= nil, xp = if acc then xp else 0 })
		end
		return true, 200, { ok = true, duplicate = false, players = out }
	end
	local id = body.roblox_id
	if type(id) ~= "number" then
		return refuse(400, "bad_request", "roblox_id is missing")
	end

	if action == "profile" then
		return true, 200, profile(id)
	elseif action == "link" then
		local code = string.upper((string.gsub(tostring(body.code), "%s", "")))
		local tier = CODES[code]
		if not tier then
			return false, 200, { ok = false, error = "bad_code", message = "That code is wrong or has expired. Make a new one on your profile." }
		end
		accounts[id] = accounts[id]
			or {
				coins = START.coins, tokens = START.tokens, tier = tier, weeks = START.weeksEnrolled, name = "Test student", daily = Mini.newDaily(),
				xp = 2400 + id % 997, weekXp = 180 + id % 97,
			}
		local p = profile(id)
		p.ok = true
		return true, 200, p
	end

	local a = accounts[id]
	if not a then
		if action == "spend" or action == "convert" or action == "boost" or action == "speedup" or action == "milestone" then
			return false, 200, { ok = false, error = "not_linked", message = "Link your account first.", linked = false }
		end
		return true, 200, { linked = false }
	end

	if action == "wallet" then
		return true, 200, {
			linked = true, tokens = a.tokens, coins = a.coins,
			minigames = { entry = Config.MiniGames.EntryTokens, won_today = a.daily.won, daily_cap = Config.MiniGames.DailyTokenCap },
			convert = { step = 2, rate = 2.5, max = a.tokens - a.tokens % 2 },
		}
	elseif action == "questions" then
		local list = {}
		for i = 1, math.clamp(tonumber(body.count) or 5, 1, 20) do
			table.insert(list, { id = "mock-" .. i, prompt = "Test question " .. i .. ": what is " .. i .. " + " .. i .. "?", options = { tostring(i * 2), tostring(i * 2 + 1), tostring(i), "0" }, correct = 0 })
		end
		return true, 200, list
	elseif action == "result" then
		local right = 0
		for _, ans in (if type(body.answers) == "table" then body.answers else {}) do
			if ans.choice == 0 then
				right += 1
			end
		end
		return true, 200, { linked = true, right = right, xp = right * 5 + (if body.won then 20 else 0), coins = 0 }
	elseif action == "speedup_questions" then
		local list = {}
		for i = 1, math.clamp(tonumber(body.count) or 3, 1, 10) do
			table.insert(list, {
				id = "rev-" .. math.random(1, 1e6), kind = if i == 1 then "revision" else "bank",
				prompt = "Test question: what is " .. i .. " + " .. i .. "?",
				options = { tostring(i * 2 + 1), tostring(i * 2), tostring(i) }, correct = 1,
				explanation = i .. " + " .. i .. " = " .. i * 2 .. ".", topic = "Test topic",
			})
		end
		return true, 200, { linked = true, questions = list }
	elseif action == "notes" then
		local fake: { { topic: string, text: string, from_tutor: boolean? } } = {
			{ topic = "Algebra", text = "Factorise first: x² + 5x + 6 = (x + 2)(x + 3)" },
			{ topic = "Biology", text = "Enzymes speed up reactions. Too hot and they denature." },
			{ topic = "Chemistry", text = "Acid + alkali -> salt + water (neutralisation)" },
			{ topic = "Physics", text = "Ohm's law: V = I × R. Check the units!" },
			{ topic = "English", text = "PEE: Point, Evidence, Explain" },
			{ topic = "History", text = "Causes: long-term, short-term, trigger" },
			{ topic = "Geography", text = "Erosion: hydraulic action, abrasion, attrition, solution" },
			{ topic = "Maths", text = "Gradient = rise / run" },
			{ topic = "Tutor tip", text = "Do past papers under timed conditions", from_tutor = true },
			{ topic = "Computer Science", text = "Binary 1010 = 10 in denary" },
		}
		local list = {}
		for i = 1, math.min(#fake, math.clamp(tonumber(body.count) or 8, 1, 20)) do
			local n = fake[i]
			table.insert(list, { id = "note-" .. i, topic = n.topic, text = n.text, from_tutor = n.from_tutor == true })
		end
		return true, 200, { linked = true, notes = list }
	elseif action == "speedup" then
		local bid, secs = body.build_id, body.build_seconds
		if type(bid) ~= "string" or #bid < 1 or #bid > 100 then
			return refuse(400, "bad_request", "bad build id")
		end
		if type(secs) ~= "number" or secs < 1 or secs > 2592000 then
			return refuse(400, "bad_request", "build_seconds must be 1 to 2592000")
		end
		local sp = speedups[bid] or { seconds = secs, right = 0, answered = {} }
		speedups[bid] = sp
		local right, wrong, ignored = 0, 0, 0
		for _, ans in (if type(body.answers) == "table" then body.answers else {}) do
			if sp.answered[ans.question_id] then
				ignored += 1
			else
				sp.answered[ans.question_id] = true
				if ans.choice == 1 then -- every mock question's answer is option 2
					right += 1
				else
					wrong += 1
				end
			end
		end
		sp.right += right
		local maxCut = math.floor(sp.seconds * 0.5)
		return true, 200, {
			ok = true, linked = true, build_id = bid, build_seconds = sp.seconds, right = right, wrong = wrong, ignored = ignored,
			right_total = sp.right, cut_seconds = math.min(maxCut, math.floor(sp.seconds * 0.1 * sp.right)), max_cut_seconds = maxCut,
		}
	elseif action == "convert" then
		return once(body.request_id, function()
			local t = body.tokens
			if type(t) ~= "number" or t < 2 or t % 2 ~= 0 then
				return refuse(400, "bad_request", "convert tokens in steps of 2")
			end
			if a.tokens < t then
				return refuse(400, "bad_request", "not enough tokens (you have " .. a.tokens .. ")")
			end
			local gained = math.floor(t * 2.5)
			a.tokens -= t
			a.coins += gained
			return true, 200, {
				ok = true, duplicate = false, converted = { tokens = t, coins = gained }, linked = true,
				coins = a.coins, tokens = a.tokens, convert = { step = 2, rate = 2.5, max = a.tokens - a.tokens % 2 },
			}
		end)
	elseif action == "spend" then
		if body.currency ~= nil and body.currency ~= "coins" then
			return refuse(400, "bad_request", "only coins can be spent")
		end
		return once(body.request_id, function()
			local amount = body.amount
			if type(amount) ~= "number" or amount < 1 or amount > 5000 or amount % 1 ~= 0 then
				return refuse(400, "bad_request", "the game can spend at most 5000 coins at a time")
			end
			if a.coins < amount then
				return refuse(400, "bad_request", "not enough coins (you have " .. a.coins .. ")")
			end
			a.coins -= amount
			return true, 200, {
				ok = true, duplicate = false, spent = { coins = amount, item = body.item }, linked = true,
				coins = a.coins, tokens = a.tokens, convert = { step = 2, rate = 2.5, max = a.tokens - a.tokens % 2 },
			}
		end)
	elseif action == "milestone" then
		-- PROPOSED action: the website would pick the real reward; these are only test numbers
		local REWARDS: { [string]: { xp: number, coins: number } } = { tycoon_complete = { xp = 250, coins = 50 }, as_one_year = { xp = 150, coins = 25 } }
		local reward = REWARDS[tostring(body.milestone)]
		if not reward then
			return refuse(400, "bad_request", "unknown milestone")
		end
		return once(body.request_id, function()
			a.coins += reward.coins
			a.xp += reward.xp
			a.weekXp += reward.xp
			return true, 200, { ok = true, duplicate = false, milestone = body.milestone, xp = reward.xp, coins = reward.coins, linked = true }
		end)
	elseif action == "quiz_answers" then
		-- PROPOSED action: test numbers (5 XP a right answer); every mock question's answer is option 2
		local right, wrong = 0, 0
		for _, ans in (if type(body.answers) == "table" then body.answers else {}) do
			if ans.choice == 1 then
				right += 1
			else
				wrong += 1
			end
		end
		a.xp += right * 5
		a.weekXp += right * 5
		return true, 200, { linked = true, right = right, wrong = wrong, xp = right * 5 }
	elseif action == "boost" then
		local stages = body.stages
		if type(stages) ~= "number" or stages < 0 or stages > 7 or stages % 1 ~= 0 then
			return refuse(400, "bad_request", "bad stages")
		end
		local pet = if type(body.pet) == "string" and body.pet ~= "" then body.pet else nil
		local xp, coins = BoostRules.compute(stages, if pet then { [pet] = true } else {})
		return true, 200, { linked = true, stages = stages, pet = pet, xp_mult = xp, coin_mult = coins }
	end
	return refuse(400, "bad_request", "unknown action")
end

return MockBackend
