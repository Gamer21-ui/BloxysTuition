--!strict
-- A fake website (API v6 shapes), used only in Studio when no API key is set, so the whole game can be tried
-- without the real website. It forgets everything when the test session stops.
--
-- Link codes it accepts:  ABC234 (O Level student, Bloxy theme)
--                         ASYEAR (AS Level student, past the 365-day milestone, Retro theme)
--                         ASSOON (AS Level student, 200 days in: as_one_year answers not_yet, Bloxy (dark) theme)
--                         FAST22 (A Level student: fast track at 40% prices and 3.5x shorter gates, left off the
--                                 leaderboards, Dark Gamer theme)
-- Change the starting numbers below to try other situations.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BoostRules = require(ReplicatedStorage.Shared.BoostRules)
local Config = require(ReplicatedStorage.Shared.Config)
local Mini = require(ReplicatedStorage.Shared.MiniGameRules)

local MockBackend = {}

local START = {
	coins = 9000, -- enough to try every upgrade
	tokens = 60,
	daysEnrolled = 400, -- every stage open; set to 0 to see the week-gates
}

-- the website's themes (profile.theme): background / surface / accent / text
local THEMES: { [string]: { [string]: string } } = {
	bloxy = { name = "Bloxy", background = "#EFF7FF", surface = "#FFFFFF", accent = "#58CC02", text = "#1E293B" },
	bloxy_dark = { name = "Bloxy (dark)", background = "#131F24", surface = "#202F36", accent = "#58CC02", text = "#F1F7FA" },
	dark_gamer = { name = "Dark Gamer", background = "#090911", surface = "#11111F", accent = "#FF4655", text = "#E9EBFF" },
	retro = { name = "Retro", background = "#D8D8D8", surface = "#FFFFFF", accent = "#0D69AC", text = "#141414" },
	retro_dark = { name = "Retro (dark)", background = "#1E1E22", surface = "#303036", accent = "#348ED6", text = "#EBEBEB" },
}

local CODES: { [string]: { tier: string, days: number, theme: string } } = {
	ABC234 = { tier = "O", days = START.daysEnrolled, theme = "bloxy" },
	ASYEAR = { tier = "AS", days = START.daysEnrolled, theme = "retro" },
	ASSOON = { tier = "AS", days = 200, theme = "bloxy_dark" },
	FAST22 = { tier = "A", days = START.daysEnrolled, theme = "dark_gamer" },
}

local AS_DAYS = 365 -- economy rule as_milestone_days
local MILESTONES: { [string]: { xp: number, coins: number, title: string, items: { { [string]: string } } } } = {
	tycoon_complete = {
		xp = 250, coins = 50, title = "Academy Architect",
		items = {
			{ kind = "title", code = "t-architect", name = "Academy Architect" },
			{ kind = "frame", code = "architect", name = "Architect Frame" },
			{ kind = "name_style", code = "architect", name = "Architect Name" },
		},
	},
	as_one_year = {
		xp = 150, coins = 25, title = "AS Graduate",
		items = { { kind = "title", code = "t-as-graduate", name = "AS Graduate" }, { kind = "frame", code = "as_laurel", name = "AS Laurel" } },
	},
}

type Account = {
	coins: number, tokens: number, tier: string, days: number, joined: number, name: string, theme: string,
	daily: Mini.Daily, xp: number, alltimeXp: number, weekXp: number,
	milestones: { [string]: { [string]: any } }, -- key -> the first answer
	duels: { count: number, against: { [number]: number } }, -- counted duels (the mock never starts a new day)
	answered: { [string]: { [string]: boolean } }, -- match_id -> question ids already counted
}
local accounts: { [number]: Account } = {}
local issued: { [string]: number } = {} -- question id -> its right option (what the fake website handed out)
local duels: { [string]: { [string]: any } } = {} -- match_id -> the first answer

local DAY = 86400
local function iso(t: number): string
	return os.date("!%Y-%m-%dT%H:%M:%S+00:00", t)
end
-- next Monday 00:00 Mauritius time (Sunday 20:00 UTC)
local function weekResetsAt(now: number): number
	local MU = 4 * 3600
	local days = math.floor((now + MU) / DAY) + 3
	return ((math.floor(days / 7) + 1) * 7 - 3) * DAY - MU
end

local function addXp(a: Account, xp: number)
	a.xp += xp
	a.alltimeXp += xp
	a.weekXp += xp
end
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
	local fast = a.tier == "A"
	local milestones = {}
	for key, m in a.milestones do
		table.insert(milestones, { key = key, granted_at = m.granted_at, xp = m.xp, coins = m.coins, title = m.title })
	end
	return {
		linked = true,
		name = a.name,
		role = "student",
		tier = a.tier,
		coins = a.coins,
		tokens = a.tokens,
		weeks_enrolled = a.days // 7,
		days_enrolled = a.days,
		xp_boost = 1,
		xp = a.xp, -- towards the level
		level = 1 + a.xp // 500,
		prestige = 0,
		subjects = { "computer-science", "business" },
		alltime_xp = a.alltimeXp, -- the all-time board's score
		week_xp = a.weekXp, -- the weekly board's score
		week_resets_at = iso(weekResetsAt(os.time())),
		track = {
			name = if fast then "a_fast" elseif a.tier == "AS" then "as" else "standard",
			cost_percent = if fast then 40 else 100,
			gate_divisor = if fast then 3.5 else 1,
			on_leaderboards = not fast,
			as_year_at = if a.tier == "AS" then string.sub(iso(a.joined + AS_DAYS * DAY), 1, 10) else nil,
		},
		milestones = milestones,
		title = "Rising Star (test)",
		theme = THEMES[a.theme],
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

-- Tutor events in test mode, like the website's `events` action: set attributes on Workspace in Studio
-- (Properties > Attributes) while playing:
--   TestDoubleXp  (bool)  ticked = exam week double XP is on (quiz_answers / duel_result answer with doubled xp)
--   TestLiveQuiz  (bool)  ticking it = the tutor pressing Start live quiz (live_quiz_at = that moment, for
--                         LIVE_QUIZ_MINUTES); unticking it = Stop. Untick and tick again for another quiz.
local LIVE_QUIZ_MINUTES = 10 -- the website's economy rule live_quiz_minutes
local liveQuizAt: number? = nil
local function isoUtc(t: number): string
	return os.date("!%Y-%m-%dT%H:%M:%SZ", t) :: string
end
local function doubleXp(): boolean
	return workspace:GetAttribute("TestDoubleXp") == true
end
local function mockEvents(): { [string]: any }
	local pressed = workspace:GetAttribute("TestLiveQuiz") == true
	if not pressed then
		liveQuizAt = nil
	elseif not liveQuizAt then
		liveQuizAt = os.time() -- pressed now; pressing again while it runs keeps the same time
	end
	local at = liveQuizAt
	if at and os.time() - at > LIVE_QUIZ_MINUTES * 60 then
		at = nil -- back to null after 10 minutes (until it's unticked and ticked again)
	end
	return { double_xp = doubleXp(), live_quiz_at = if at then isoUtc(at) else nil }
end

function MockBackend.handle(action: string, body: { [string]: any }): (boolean, number, any)
	task.wait(0.2) -- feel like a real network call
	if action == "ping" then
		return true, 200, { ok = true, api = 6, db = 6, mock = true }
	elseif action == "events" then
		return true, 200, { ok = true, events = mockEvents(), time = isoUtc(os.time()) }
	elseif string.sub(action, 1, 9) == "minigame_" then
		return minigame(action, body)
	elseif action == "duel_result" then
		-- the result only: a counted win 20 XP, a draw 10, a loss 0 (right answers pay through quiz_answers).
		-- At most 5 counted duels a day, 3 against the same opponent; later ones are recorded with counted = false.
		local mid = body.match_id
		if type(mid) ~= "string" or #mid < 4 or #mid > 80 then
			return refuse(400, "bad_request", "bad match id")
		end
		if duels[mid] then
			local copy = table.clone(duels[mid])
			copy.duplicate = true
			return true, 200, copy
		end
		local players: { { [string]: any } } = if type(body.players) == "table" then body.players :: any else {}
		if #players ~= 2 then
			return refuse(400, "bad_request", "a duel needs two different players")
		end
		local a1, a2 = tonumber(players[1].roblox_id), tonumber(players[2].roblox_id)
		if not a1 or not a2 or a1 == a2 then
			return refuse(400, "bad_request", "a duel needs two different players")
		end
		if players[1].won == true and players[2].won == true then
			return refuse(400, "bad_request", "only one player can win a duel (both false = a draw)")
		end
		local draw = players[1].won ~= true and players[2].won ~= true
		local out: { { [string]: any } } = {}
		for i, pl in players do
			local uid = if i == 1 then a1 else a2
			local other = if i == 1 then a2 else a1
			local acc = accounts[uid]
			local result = if draw then "draw" elseif pl.won == true then "win" else "loss"
			local counted = acc ~= nil and acc.duels.count < 5 and (acc.duels.against[other] or 0) < 3
			local xp = 0
			if acc and counted then
				acc.duels.count += 1
				acc.duels.against[other] = (acc.duels.against[other] or 0) + 1
				xp = (if result == "win" then 20 elseif result == "draw" then 10 else 0) * (if doubleXp() then 2 else 1)
				addXp(acc, xp)
			end
			table.insert(out, ({ roblox_id = uid, linked = acc ~= nil, result = result, counted = counted, xp = xp } :: any))
		end
		local answer = { ok = true, duplicate = false, match_id = mid, players = out }
		duels[mid] = answer
		return true, 200, answer
	elseif action == "leaderboard" then
		-- linked test accounts (not the A Level fast track) plus made-up rows; rows carry no website names
		local weekly = body.board == "weekly"
		if body.board ~= "alltime" and not weekly then
			return refuse(400, "bad_request", "board must be alltime or weekly")
		end
		local rows: { { [string]: any } } = {}
		for uid, acc in accounts do
			if acc.tier ~= "A" then
				table.insert(rows, ({ roblox_id = uid, title = "Rising Star (test)", level = 1 + acc.xp // 500, prestige = 0, xp = if weekly then acc.weekXp else acc.alltimeXp } :: any))
			end
		end
		local FAKE: { { name: string?, all: number, week: number } } = {
			{ name = "TestOwl", all = 5200, week = 410 }, { name = "TestFox", all = 4100, week = 260 }, { name = "TestBear", all = 3300, week = 520 },
			{ name = "TestCat", all = 2100, week = 90 }, { name = nil, all = 900, week = 150 },
		}
		for _, f in FAKE do
			-- roblox_id null = a student who hasn't linked the game ("Student"); test_name is the mock's own label
			table.insert(rows, ({ roblox_id = nil, test_name = f.name, level = 3, prestige = 0, xp = if weekly then f.week else f.all } :: any))
		end
		table.sort(rows, function(x: { [string]: any }, y: { [string]: any }): boolean
			return x.xp > y.xp
		end)
		local limit = math.clamp(tonumber(body.limit) or 10, 1, 50)
		while #rows > limit do
			table.remove(rows)
		end
		for i, r in rows do
			r.rank = i
		end
		return true, 200, { board = body.board, resets_at = if weekly then iso(weekResetsAt(os.time())) else nil, rows = rows, me = nil }
	end
	local id = body.roblox_id
	if type(id) ~= "number" then
		return refuse(400, "bad_request", "roblox_id is missing")
	end

	if action == "profile" then
		return true, 200, profile(id)
	elseif action == "link" then
		local code = string.upper((string.gsub(tostring(body.code), "%s", "")))
		local c = CODES[code]
		if not c then
			return false, 200, { ok = false, error = "bad_code", message = "That code is wrong or has expired. Make a new one on your profile." }
		end
		local xp = 2400 + id % 997
		accounts[id] = accounts[id]
			or {
				coins = START.coins, tokens = START.tokens, tier = c.tier, days = c.days, joined = os.time() - c.days * DAY,
				name = "Test student", theme = c.theme, daily = Mini.newDaily(),
				xp = xp, alltimeXp = xp + 1200, weekXp = 180 + id % 97,
				milestones = {}, duels = { count = 0, against = {} }, answered = {},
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
		-- like the website: each question has its course and chapter. A scope (API v7) keeps only those inside it.
		local scope: any = if type(body.scope) == "table" then body.scope else nil
		local function fits(subject: string, number: string): boolean
			if not scope then
				return true
			end
			for _, k in (scope.subjects or {}) do
				if k == subject then
					return true
				end
			end
			for _, c in (scope.chapters or {}) do
				if c.subject == subject and c.number == number then
					return true
				end
			end
			return false
		end
		local list = {}
		local want = math.clamp(tonumber(body.count) or 5, 1, 20)
		for _ = 1, 200 do
			if #list >= want then
				break
			end
			local i = math.random(1, 24)
			local cs = math.random() < 0.5
			local subject = if cs then "computer-science" else "business"
			if fits(subject, tostring(i)) then
				local qid = "mock-" .. subject .. "-" .. i .. "-" .. math.random(1, 1e6)
				table.insert(list, {
					id = qid, prompt = string.format("Test %s ch %d: what is %d + %d?", if cs then "CS" else "Business", i, i, i),
					options = { tostring(i * 2), tostring(i * 2 + 1), tostring(i), "0" }, correct = 0,
					course = if cs then "O Level Computer Science" else "O Level Business", chapter = "Test chapter " .. i, number = tostring(i),
				})
				issued[qid] = 0
			end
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
			local qid = "rev-" .. math.random(1, 1e6)
			issued[qid] = 1
			table.insert(list, {
				id = qid, kind = if i == 1 then "revision" else "bank",
				prompt = "Test question: what is " .. i .. " + " .. i .. "?",
				options = { tostring(i * 2 + 1), tostring(i * 2), tostring(i) }, correct = 1,
				explanation = i .. " + " .. i .. " = " .. i * 2 .. ".", topic = "Test topic",
			})
		end
		return true, 200, { linked = true, questions = list }
	elseif action == "notes" then
		-- topic can be missing (null) on the website; from_tutor never comes with a name
		local fake: { { topic: string?, text: string, from_tutor: boolean? } } = {
			{ topic = "Algebra", text = "Factorise first: x² + 5x + 6 = (x + 2)(x + 3)" },
			{ topic = "Biology", text = "Enzymes speed up reactions. Too hot and they denature." },
			{ topic = "Chemistry", text = "Acid + alkali -> salt + water (neutralisation)" },
			{ topic = "Physics", text = "Ohm's law: V = I × R. Check the units!" },
			{ topic = "English", text = "PEE: Point, Evidence, Explain" },
			{ topic = "History", text = "Causes: long-term, short-term, trigger" },
			{ topic = "Geography", text = "Erosion: hydraulic action, abrasion, attrition, solution" },
			{ topic = "Maths", text = "Gradient = rise / run" },
			{ topic = nil, text = "Do past papers under timed conditions", from_tutor = true },
			{ topic = "Computer Science", text = "Binary 1010 = 10 in denary" },
			{ topic = "Business", text = "Profit = revenue - total costs" },
			{ topic = "Computer Science", text = "An algorithm is a step-by-step set of instructions.", from_tutor = true },
			{ topic = "Business", text = "Break-even: where total revenue equals total costs." },
		}
		-- like the website after v8: each note says its subject when its course is known, and `subject` filters
		local subjectOf = { ["Computer Science"] = "computer-science", Business = "business", Biology = "biology" }
		local list = {}
		local want = math.clamp(tonumber(body.count) or 8, 1, 20)
		for i, n in fake do
			local subject = if n.topic then subjectOf[n.topic] else nil
			if #list < want and (type(body.subject) ~= "string" or body.subject == subject) then
				table.insert(list, { id = "note-" .. i, topic = n.topic, text = n.text, from_tutor = n.from_tutor == true, subject = subject })
			end
		end
		return true, 200, { linked = true, notes = list }
	elseif action == "homework" then
		-- v8 (asked for in docs/website-requests): what this student still has to hand in, soonest first
		local now = os.time()
		return true, 200, { linked = true, homework = {
			{ id = "hw-1", title = "Binary and hexadecimal worksheet", kind = "worksheet", subject = "computer-science",
				course = "O Level Computer Science", due_at = isoUtc(now + 2 * DAY), xp = 80 },
			{ id = "hw-2", title = "Break-even questions 1-6", kind = "homework", subject = "business",
				course = "O Level Business", due_at = isoUtc(now - DAY), xp = 80 },
			{ id = "hw-3", title = "Past paper 2, section A", kind = "paper", subject = "computer-science",
				course = "O Level Computer Science", due_at = isoUtc(now + 9 * DAY), xp = 120 },
			{ id = "hw-4", title = "Read chapter 5 and make notes", kind = "homework", subject = "business",
				course = "O Level Business", due_at = nil, xp = 40 },
		} }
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
		-- given and paid once per student, for good; asking again answers duplicate = true
		local key = tostring(body.milestone)
		local reward = MILESTONES[key]
		if not reward then
			return refuse(400, "bad_request", "unknown milestone")
		end
		local prev = a.milestones[key]
		if prev then
			local copy = table.clone(prev)
			copy.duplicate = true
			return true, 200, copy
		end
		if key == "as_one_year" then
			if a.tier ~= "AS" then
				return false, 200, { ok = false, error = "not_eligible", message = "Only AS Level students get this milestone." }
			end
			if a.days < AS_DAYS then
				local due = string.sub(iso(a.joined + AS_DAYS * DAY), 1, 10)
				return false, 200, { ok = false, error = "not_yet", due_on = due, message = "Your AS year finishes on " .. due .. "." }
			end
		end
		a.coins += reward.coins
		addXp(a, reward.xp)
		local answer = {
			ok = true, linked = true, duplicate = false, milestone = key, xp = reward.xp, coins = reward.coins,
			granted_at = iso(os.time()), title = reward.title, items = reward.items,
		}
		a.milestones[key] = answer
		return true, 200, answer
	elseif action == "quiz_answers" then
		-- 5 XP a right answer, each question once per player per match_id; up to 60 answers a call
		local mid = body.match_id
		if type(mid) ~= "string" or #mid < 4 or #mid > 80 then
			return refuse(400, "bad_request", "bad match id")
		end
		if body.game ~= nil and (type(body.game) ~= "string" or not string.match(body.game, "^[a-z0-9_]+$") or #body.game > 30) then
			return refuse(400, "bad_request", "bad game name")
		end
		local list = if type(body.answers) == "table" then body.answers else {}
		if #list > 60 then
			return refuse(400, "bad_request", "bad answer: at most 60 answers a call")
		end
		local seen = a.answered[mid] or {}
		a.answered[mid] = seen
		local right, wrong, ignored, fresh = 0, 0, 0, 0
		for _, ans in list do
			local correct = issued[ans.question_id]
			if correct == nil or seen[ans.question_id] then
				ignored += 1
			else
				seen[ans.question_id] = true
				fresh += 1
				if ans.choice == correct then
					right += 1
				elseif ans.choice ~= nil then
					wrong += 1 -- (the website puts these on the Mistakes page as "Roblox: <game>")
				end
			end
		end
		local xp = right * 5 * (if doubleXp() then 2 else 1) -- the website doubles it in exam week, not the game
		addXp(a, xp)
		return true, 200, {
			ok = true, linked = true, match_id = mid, right = right, wrong = wrong, ignored = ignored,
			duplicate = fresh == 0 and ignored > 0, xp = xp, capped = false,
		}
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
