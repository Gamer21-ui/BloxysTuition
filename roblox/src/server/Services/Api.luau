--!strict
-- The game's only door to the website: HTTPS calls to the Vercel API (never to the database).
-- Runs on the server only; players' computers can't see this script or the key.
--
-- Website API version 6 (docs/ROBLOX-API.md on the website branch): one route, POST <url>/api/game, with the
-- shared secret in the x-game-key header and the JSON body's "action" saying what to do.
--   * Api.Path, Api.KeyHeader   the route and the header name
--   * Api.Actions               every action the game uses
--   * Api.normalizeBalance      turns the website's profile JSON into what the game uses
-- Refusals are { ok = false, error = "<code>", message = "<text>" }: players see `message`, never the code.
--
-- Where the key and address come from (see roblox/README.md):
--   1. Roblox Secrets: HttpService:GetSecret("bloxy_api_key") and ("bloxy_api_url"), or
--   2. attributes ApiKey / ApiUrl on a Configuration named "ApiSettings" in ServerStorage
--      (made by hand in Studio, never synced by Rojo, never in Git).
-- In Studio with no key set, a fake in-memory website (MockBackend) is used so everything can be tried out.

local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local IsoTime = require(game:GetService("ReplicatedStorage").Shared.IsoTime)
local MockBackend = require(script.Parent.MockBackend)

local Api = {}

Api.Path = "/api/game"
Api.KeyHeader = "x-game-key"
Api.Actions = {
	ping = true, -- {} -> { ok, api, db, time }
	events = true, -- v6, added later: {} -> { ok, events = { double_xp, live_quiz_at }, time } (the tutor's; missing = off)
	link = true, -- { roblox_id, code } -> { ok, ...profile } or { ok = false, error = "bad_code", message }
	profile = true, -- { roblox_id } -> { linked, name, tier, coins, tokens, weeks_enrolled, ... }
	wallet = true, -- { roblox_id } -> { linked, tokens, coins, today, week, minigames }
	questions = true, -- { roblox_id, count } -> [ { id, prompt, options, correct, ... } ] (correct: server only)
	result = true, -- { roblox_id, match_id, mode, won, answers } -> { linked, right, wrong, xp, ... }
	minigame_start = true, -- { match_id, mode, players = { { roblox_id, team? } } } -> match state
	minigame_finish = true, -- { match_id, winners = { roblox_id } } -> match state
	minigame_cancel = true, -- { match_id } -> match state, every entry refunded
	spend = true, -- v3: { roblox_id, currency = "coins", amount 1-5000, item, request_id } -> { ok, duplicate, spent, coins, tokens, ... }
	convert = true, -- v3: { roblox_id, tokens (steps of 2), request_id } -> { ok, duplicate, converted, coins, tokens, convert }
	boost = true, -- v3: { roblox_id, stages 0-7, pet } -> { linked, xp_mult, coin_mult }
	speedup_questions = true, -- v4: { roblox_id, count 1-10 } -> { linked, questions = { { id, kind, prompt, options, correct, explanation } } }
	speedup = true, -- v4: { roblox_id, build_id, build_seconds, answers } -> { ok, right, wrong, ignored, cut_seconds, ... }
	leaderboard = true, -- v5/v6: { board = "alltime"|"weekly", limit 1-50, roblox_id? } -> { board, resets_at, rows, me }
	-- v6 (the website's v6 SQL is installed; see Api.Live and Api.checkVersion):
	notes = true, -- { roblox_id, count 1-20 } -> { linked, notes = { { id, topic (or null), text, from_tutor } } }
	milestone = true, -- { roblox_id, milestone, request_id } -> { ok, duplicate, xp, coins, title, items } or not_yet / not_eligible
	duel_result = true, -- { match_id, players = { { roblox_id, right, health_left, won } } } -> { ok, duplicate, players = { { roblox_id, linked, result, counted, xp } } }
	quiz_answers = true, -- { roblox_id, match_id, game?, answers (max 60) } -> { linked, right, wrong, ignored, duplicate, xp }
	-- v8 (asked for in docs/website-requests/0049_game_study_desk.sql; off until the website says api 8):
	homework = true, -- { roblox_id } -> { linked, homework = { { id, title, kind, subject, course, due_at, xp } } } (still to hand in)
	-- gone in v6: "track" (now profile.track) and "tycoon_complete" (now milestone "tycoon_complete")
}
Api.Version = 6 -- the API and database version these actions need (ping: { api, db })
-- The v6 actions. All on: the website answers them since API v6 / db 6. Api.checkVersion switches them off again
-- (with a warning) if the website's ping says it is older, so an un-updated website is never sent calls it can't take.
Api.Live = {
	notes = true,
	milestone = true,
	quiz_answers = true,
	duel_result = true,
	leaderboard = true,
	-- v7 (not on the website yet: docs/website-requests/0046_game_question_scope.sql): questions takes an optional
	-- scope { subjects, chapters = { { subject, number } } }. Turned on by checkVersion once the website says api 7.
	question_scope = false,
	-- v8 (docs/website-requests/0049_game_study_desk.sql): the study screen's homework list, and notes that say their
	-- subject. Turned on by checkVersion once the website says api 8; until then the study screen says homework
	-- isn't connected yet and sorts notes by their topic.
	homework = false,
	notes_subject = false,
}

-- may the game call this action now? (always in test mode)
function Api.canUse(action: string): boolean
	local live = (Api.Live :: { [string]: boolean })[action]
	return live ~= false or Api.isMock()
end
Api.Timeout = 15
Api.Retries = 2 -- extra tries on network errors, 429 and 5xx (v2: every call can be repeated with the same body)

export type Result = {
	ok: boolean, -- the call reached the website and it said yes
	status: number, -- HTTP status (0 = network error)
	data: any?, -- the JSON answer (an object, or a list for "questions")
	code: string?, -- the website's error code (bad_code, rate_limited, ...) when it said no
	error: string?, -- a message safe to show the student
}

export type Track = {
	name: string, -- "standard" (O Level), "as" or "a_fast" (A Level, A2: the fast track)
	costPercent: number, -- tycoon prices are this % of the normal price (40 on the fast track)
	gateDivisor: number, -- week-gates are divided by this (3.5 on the fast track)
	onLeaderboards: boolean, -- false for A Level students and tutors
	asYearAt: number?, -- AS only: unix time of the one-year milestone (365 days enrolled)
}

export type Balance = {
	linked: boolean,
	name: string?, -- the student's website name: shown ONLY to that player (a welcome line), never overhead or on a board
	role: string?, -- "student" or "tutor"
	coins: number,
	tokens: number,
	tier: string?, -- "O", "AS" or "A" (A Level, A2 = fast track)
	daysEnrolled: number,
	convertStep: number?,
	convertRate: number?, -- coins per token
	convertMax: number?, -- most tokens they can convert right now (weekly coin cap)
	theme: { [string]: any }?, -- the GUI theme picked on the website: { name, background, surface, accent, text } ("#RRGGBB")
	xp: number?, -- XP towards their level (starts again on prestige or a comeback reset)
	level: number?,
	subjects: { string }?, -- the website's subject keys they take ("computer-science", "business"); nil = not chosen
	prestige: number?, -- how many times they have prestiged on the website (0 = never)
	alltimeXp: number?, -- every XP ever earned, boosts included (the all-time board's score)
	weekXp: number?, -- XP since Monday 00:00 Mauritius time, before multipliers (the weekly board's score)
	weekResetsAt: number?, -- unix time the week starts again (Sunday 20:00 UTC)
	track: Track?, -- v6 profile.track (nil from answers that don't carry it, e.g. spend)
	milestones: { [string]: boolean }?, -- v6: milestones the website has given for good (tycoon_complete, as_one_year)
	siteTitle: string?, -- the title picked on the website, shown over their head if they choose it
}

-- ---------------------------------------------------------------- settings

local settingsCache: { url: any?, key: any?, mock: boolean }? = nil

local function trySecret(name: string): any?
	local ok, secret = pcall(function()
		return (HttpService :: any):GetSecret(name)
	end)
	if ok and secret ~= nil then
		return secret
	end
	return nil
end

local function settings()
	if settingsCache then
		return settingsCache
	end
	local cfg = ServerStorage:FindFirstChild("ApiSettings")
	local url: any = cfg and cfg:GetAttribute("ApiUrl")
	local key: any = cfg and cfg:GetAttribute("ApiKey")
	if type(key) ~= "string" or #key < 24 then
		key = trySecret("bloxy_api_key")
	end
	if type(url) ~= "string" or url == "" then
		-- a Secret's value can't be read, only sent: the path is added with AddSuffix in Api.request
		url = trySecret("bloxy_api_url")
	end
	local useMock = false
	if key == nil or url == nil or url == "" then
		if RunService:IsStudio() then
			useMock = true
			warn("[Api] No API key/URL set: using the fake website for testing (Studio only). See roblox/README.md.")
		else
			warn("[Api] No API key/URL set: linking and the economy are switched off. See roblox/README.md.")
		end
	end
	if type(url) == "string" then
		url = (string.gsub(url, "/+$", ""))
	end
	settingsCache = { url = url, key = key, mock = useMock }
	return settingsCache :: any
end

function Api.isMock(): boolean
	return settings().mock
end

function Api.isConfigured(): boolean
	local s = settings()
	return s.mock or (s.url ~= nil and s.key ~= nil)
end

-- ---------------------------------------------------------------- throttle
-- Roblox allows 500 HTTP requests a minute per server; stay well under it.
local BUDGET = 300
local windowStart = os.clock()
local used = 0
local function takeBudget(): boolean
	local now = os.clock()
	if now - windowStart >= 60 then
		windowStart = now
		used = 0
	end
	if used >= BUDGET then
		return false
	end
	used += 1
	return true
end

-- ---------------------------------------------------------------- core request

-- Refusals: { ok = false, error = "<code>", message = "<text>" }. Players see `message` (never `error`, a code):
-- 200 (bad_code, not_linked, ...), 400 (spend/convert economy rules: "not enough coins (you have 120)") and 429.
local function friendlyError(status: number, data: { [string]: any }?): string
	local code = data and data.error
	local msg = data and data.message
	if type(msg) == "string" and #msg > 0 and #msg < 200 and (status == 200 or status == 400 or status == 429) then
		return (string.upper(string.sub(msg, 1, 1)) .. string.sub(msg, 2))
	end
	if code == "sql_update_needed" then
		return "The website is being updated. Try again later."
	elseif status == 0 then
		return "Couldn't reach the website. Try again in a moment."
	elseif status == 401 or status == 403 then
		return "The game isn't allowed to talk to the website right now."
	elseif status == 429 then
		return "Too many tries. Wait a minute."
	elseif status >= 500 then
		return "The website had a problem. Try again later."
	end
	return "Something went wrong."
end

local function codeOf(data: any): string?
	return if type(data) == "table" and type(data.error) == "string" then data.error else nil
end

-- quick = one try, no retries (for calls a player is waiting on, like a match's questions)
function Api.request(action: string, body: { [string]: any }, quick: boolean?): Result
	assert(Api.Actions[action], "unknown API action " .. action)
	body.action = action
	local s = settings()
	if s.mock then
		local ok, status, data = MockBackend.handle(action, body)
		return { ok = ok, status = status, data = data, code = if ok then nil else codeOf(data), error = if ok then nil else friendlyError(status, data) }
	end
	if not s.url or not s.key then
		return { ok = false, status = 0, data = nil, error = "The website link isn't set up yet." }
	end
	local fullUrl: any = if type(s.url) == "string" then s.url .. Api.Path else s.url:AddSuffix(Api.Path)

	local attempt = 0
	while true do
		attempt += 1
		if not takeBudget() then
			return { ok = false, status = 429, data = nil, error = "The game is busy. Try again in a minute." }
		end
		local okCall, response = pcall(function()
			return HttpService:RequestAsync({
				Url = fullUrl,
				Method = "POST",
				Headers = {
					["Content-Type"] = "application/json",
					[Api.KeyHeader] = s.key,
				},
				Body = HttpService:JSONEncode(body),
				Compress = Enum.HttpCompression.None,
			})
		end)
		local status = 0
		local data: any = nil
		if okCall and response then
			status = response.StatusCode
			local okJson, decoded = pcall(function()
				return HttpService:JSONDecode(response.Body :: string)
			end)
			if okJson and type(decoded) == "table" then
				data = decoded
			end
		else
			warn("[Api] " .. action .. " failed: " .. tostring(response))
		end

		local retryable = status == 0 or status == 429 or status >= 500
		if retryable and not quick and attempt <= Api.Retries then
			task.wait(0.5 * 2 ^ attempt)
		else
			-- 2xx with { ok = false } is the website saying no (wrong code, not enough tokens, ...)
			local ok = status >= 200 and status < 300 and not (type(data) == "table" and data.ok == false)
			-- (`events` is polled all the time: a website without it yet answers 400 / 503, quietly = no events)
			if not ok and status ~= 200 and status ~= 0 and action ~= "events" then
				warn(string.format("[Api] %s: HTTP %d %s", action, status, tostring(codeOf(data))))
			end
			return {
				ok = ok,
				status = status,
				data = data,
				code = if ok then nil else codeOf(data),
				error = if ok then nil else friendlyError(status, if type(data) == "table" then data else nil),
			}
		end
	end
end

-- ---------------------------------------------------------------- normalizers
-- One place to map the website's field names to the game's.

local function num(...: any): number?
	for i = 1, select("#", ...) do
		local v = select(i, ...)
		if type(v) == "number" then
			return v
		elseif type(v) == "string" and tonumber(v) then
			return tonumber(v)
		end
	end
	return nil
end

local isoToUnix = IsoTime.parse -- "2026-12-20T20:00:00+00:00", or a date ("2027-03-02", midnight Mauritius)

function Api.normalizeBalance(data: { [string]: any }?): Balance
	local d: { [string]: any } = data or {}
	-- some routes wrap the profile: { ok, profile = {...} } or { ok, balance = {...} }
	local p: { [string]: any } = (type(d.profile) == "table" and d.profile) or (type(d.balance) == "table" and d.balance) or d
	local linked = p.linked
	if linked == nil then
		linked = d.linked
	end
	if linked == nil then
		linked = p.coins ~= nil -- a balance with numbers in it means linked
	end

	local days = num(p.days_enrolled, p.daysEnrolled)
	if not days then
		local weeks = num(p.weeks_enrolled, p.weeksEnrolled)
		if weeks then
			days = weeks * 7
		end
	end
	if not days then
		local since = isoToUnix(p.enrolled_at or p.approved_at or p.joined_at or p.created_at)
		if since then
			days = math.max(0, (os.time() - since) / 86400)
		end
	end

	local tokens = num(p.tokens, p.token_balance)
	if not tokens and type(p.tokens) == "table" then
		tokens = num(p.tokens.balance)
	end
	local convert = type(p.convert) == "table" and p.convert or p
	local milestones: { [string]: boolean }? = nil
	if type(p.milestones) == "table" then
		local got: { [string]: boolean } = {}
		for _, m in p.milestones do
			if type(m) == "table" and type(m.key) == "string" then
				got[m.key] = true
			end
		end
		milestones = got
	end
	local track: Track? = nil
	if type(p.track) == "table" then
		local t = p.track
		track = {
			name = if type(t.name) == "string" then t.name else "standard",
			costPercent = math.clamp(num(t.cost_percent) or 100, 1, 100),
			gateDivisor = math.max(1, num(t.gate_divisor) or 1),
			onLeaderboards = t.on_leaderboards ~= false,
			asYearAt = isoToUnix(t.as_year_at),
		}
	end

	return {
		linked = linked == true,
		name = if type(p.name) == "string" then p.name elseif type(p.display_name) == "string" then p.display_name else nil,
		role = if type(p.role) == "string" then p.role else nil,
		coins = num(p.coins) or 0,
		tokens = tokens or 0,
		tier = if type(p.tier) == "string" then p.tier else nil,
		daysEnrolled = days or 0,
		convertStep = num(convert.convert_step, convert.step, convert.convert_step_tokens),
		convertRate = num(convert.convert_rate, convert.rate, convert.convert_coins_per_token),
		convertMax = num(convert.convert_max, convert.max),
		theme = if type(p.theme) == "table" then p.theme :: any else nil,
		xp = num(p.xp),
		level = num(p.level),
		prestige = num(p.prestige),
		subjects = (function(): { string }?
			if type(p.subjects) ~= "table" then
				return nil
			end
			local out = {}
			for _, k in p.subjects do
				if type(k) == "string" and #k <= 40 then
					table.insert(out, k)
				end
			end
			return out
		end)(),
		alltimeXp = num(p.alltime_xp),
		weekXp = num(p.week_xp),
		weekResetsAt = isoToUnix(p.week_resets_at),
		track = track,
		milestones = milestones,
		siteTitle = if type(p.title) == "string" and p.title ~= "" then p.title else nil,
	}
end

-- ---------------------------------------------------------------- calls (v2)

-- is everything set up? { ok, api, db, time }; a 503 means the website's SQL update isn't installed
function Api.ping(): Result
	return Api.request("ping", {})
end

-- The tutor's events, for the whole game (EventService polls it): its `events` field as sent and the website's
-- clock (unix seconds), or nil, nil when the call fails. A website without it answers 400 bad_request, and 503
-- sql_update_needed before its SQL update: both quietly mean "no events". One quick try, no retries (the next
-- poll comes soon).
function Api.events(): (any, number?)
	local r = Api.request("events", {}, true)
	if not r.ok or type(r.data) ~= "table" then
		return nil, nil
	end
	return r.data.events, IsoTime.parse(r.data.time)
end

-- Called once when the server starts: if the website says it is older than Api.Version (api or db), the v6
-- actions are switched off for this server and the owner gets a warning in the server log. If the ping itself
-- fails (network trouble), they stay on: each call then fails on its own and the game carries on without it.
function Api.checkVersion()
	if Api.isMock() or not Api.isConfigured() then
		return
	end
	local r = Api.ping()
	local api = if r.ok and type(r.data) == "table" then num(r.data.api) else nil
	local db = if r.ok and type(r.data) == "table" then num(r.data.db) else nil
	if r.code == "sql_update_needed" or (api and api < Api.Version) or (db and db < Api.Version) then
		local live = Api.Live :: { [string]: boolean }
		for k in live do
			live[k] = false
		end
		warn(string.format("[Api] The website says api %s / db %s; the game needs %d. Notes, milestones, quiz answers, duel results and the boards are off until it is updated.", tostring(api), tostring(db), Api.Version))
	elseif api and db then
		local live = Api.Live :: { [string]: boolean }
		live.question_scope = api >= 7 and db >= 7
		live.homework = api >= 8 and db >= 8
		live.notes_subject = api >= 8 and db >= 8
		print(string.format("[Api] Website api %d / db %d: everything is on%s.", api, db,
			if live.question_scope then ", questions filtered by subject and chapter on the website" else " (subject and chapter choices are filtered by the game)"))
	end
end

function Api.link(userId: number, code: string): (Result, Balance?)
	local r = Api.request("link", { roblox_id = userId, code = code })
	if r.ok then
		return r, Api.normalizeBalance(r.data)
	end
	return r, nil
end

-- who is this player: name, tier, coins, tokens, weeks enrolled ({ linked = false } if not linked)
function Api.profile(userId: number): (Result, Balance?)
	local r = Api.request("profile", { roblox_id = userId })
	if r.ok then
		return r, Api.normalizeBalance(r.data)
	end
	return r, nil
end
Api.balance = Api.profile

-- tokens, coins and the mini-game rules as the website has them now
function Api.wallet(userId: number): Result
	return Api.request("wallet", { roblox_id = userId })
end

-- Questions for a match (Phase 8). Each has a `correct` index that must never be sent to a client.
-- scope (optional, Scope.toApi): only sent once the website takes it (Api.Live.question_scope, v7)
function Api.questions(userId: number, count: number, quick: boolean?, scope: any?): Result
	local body: { [string]: any } = { roblox_id = userId, count = math.clamp(math.floor(count), 1, 20) }
	if scope and Api.canUse("question_scope") then
		body.scope = scope
	end
	return Api.request("questions", body, quick)
end

export type Answer = { question_id: string, choice: number?, ms: number? }

-- A match's answers: the website checks them and pays XP (the same matchId twice pays once).
function Api.result(userId: number, matchId: string, mode: string, won: boolean, answers: { Answer }): Result
	return Api.request("result", { roblox_id = userId, match_id = matchId, mode = mode, won = won, answers = answers })
end

-- ---------------------------------------------------------------- mini-games (v2)
-- The website decides who pays the entry and what the winners get; the game only says who played and who won.

export type MatchPlayer = {
	userId: number,
	linked: boolean,
	team: number?,
	forTokens: boolean, -- paid the entry
	paid: number,
	reason: string?, -- why they play for nothing: not_linked, daily_cap, repeat_opponent, no_tokens, ...
	payout: number,
	refund: number,
	tokens: number?, -- balance after the call (nil if not linked)
}
export type Match = { status: string, pot: number, entry: number, draw: boolean, players: { [number]: MatchPlayer } }

function Api.normalizeMatch(data: any): Match
	local d = if type(data) == "table" then data else {}
	local players: { [number]: MatchPlayer } = {}
	for _, p in (if type(d.players) == "table" then d.players else {}) do
		local id = num(p.roblox_id)
		if id then
			players[id] = {
				userId = id,
				linked = p.linked == true,
				team = num(p.team),
				forTokens = p.for_tokens == true,
				paid = num(p.paid) or 0,
				reason = if type(p.reason) == "string" then p.reason else nil,
				payout = num(p.payout) or 0,
				refund = num(p.refund) or 0,
				tokens = num(p.tokens),
			}
		end
	end
	return {
		status = if type(d.status) == "string" then d.status else "open",
		pot = num(d.pot) or 0,
		entry = num(d.entry) or 0,
		draw = d.draw == true,
		players = players,
	}
end

-- players: { { userId, team? } }; matchId: 4-80 characters, new for every match (same id again = a retry)
function Api.minigameStart(matchId: string, mode: string, players: { { userId: number, team: number? } }, game: string?): (Result, Match?)
	local list = {}
	for _, p in players do
		table.insert(list, { roblox_id = p.userId, team = if mode == "team" then p.team else nil })
	end
	local r = Api.request("minigame_start", { match_id = matchId, mode = mode, players = list, game = game })
	return r, if r.ok then Api.normalizeMatch(r.data) else nil
end

-- winners: the whole winning team, or the one winner; {} = a draw (everyone's entry back)
function Api.minigameFinish(matchId: string, winners: { number }): (Result, Match?)
	local r = Api.request("minigame_finish", { match_id = matchId, winners = winners })
	return r, if r.ok then Api.normalizeMatch(r.data) else nil
end

-- the match didn't finish: every entry back
function Api.minigameCancel(matchId: string): (Result, Match?)
	local r = Api.request("minigame_cancel", { match_id = matchId })
	return r, if r.ok then Api.normalizeMatch(r.data) else nil
end

-- ---------------------------------------------------------------- revision speed-ups (v4, Phase 8)

export type SpeedupQuestion = { id: string, kind: string, prompt: string, options: { string }, correct: number, explanation: string?, topic: string?, course: string? }

-- Revision questions for this student (the tutor's own first, then their subjects' bank; O/AS/A Level only).
-- `correct` stays on the server: never send it to a client before the player answers.
function Api.speedupQuestions(userId: number, count: number, quick: boolean?): (Result, { SpeedupQuestion }?)
	local r = Api.request("speedup_questions", { roblox_id = userId, count = math.clamp(math.floor(count), 1, 10) }, quick)
	if not r.ok or type(r.data) ~= "table" or r.data.linked == false then
		return r, nil
	end
	local list: { SpeedupQuestion } = {}
	for _, q in (if type(r.data.questions) == "table" then r.data.questions else {}) do
		if type(q.id) == "string" and type(q.prompt) == "string" and type(q.options) == "table" and type(num(q.correct)) == "number" then
			local options = {}
			for _, o in q.options do
				table.insert(options, tostring(o))
			end
			table.insert(list, {
				id = q.id,
				kind = if type(q.kind) == "string" then q.kind else "bank",
				prompt = q.prompt,
				options = options,
				correct = num(q.correct) :: number,
				explanation = if type(q.explanation) == "string" then q.explanation else nil,
				topic = if type(q.topic) == "string" then q.topic else nil,
				course = if type(q.course) == "string" then q.course else nil,
			})
		end
	end
	return r, list
end

export type Note = { topic: string?, text: string, fromTutor: boolean, subject: string? }

-- Study notes for the book's flipping pages: the student's own notes and their tutor's (v6). Typed by people:
-- run topic and text through Roblox's text filter before showing them (BookService does).
function Api.notes(userId: number, count: number, subject: string?): (Result, { Note }?)
	local body: { [string]: any } = { roblox_id = userId, count = math.clamp(math.floor(count), 1, 20) }
	if subject and Api.canUse("notes_subject") then
		body.subject = subject -- v8: only notes about this subject
	end
	local r = Api.request("notes", body)
	if not r.ok or type(r.data) ~= "table" or r.data.linked == false then
		return r, nil
	end
	local list: { Note } = {}
	for _, n in (if type(r.data.notes) == "table" then r.data.notes else {}) do
		if type(n) == "table" and type(n.text) == "string" and n.text ~= "" then
			table.insert(list, {
				topic = if type(n.topic) == "string" and n.topic ~= "" then n.topic else nil,
				text = n.text,
				fromTutor = n.from_tutor == true,
				subject = if type(n.subject) == "string" and n.subject ~= "" then n.subject else nil, -- v8
			})
		end
	end
	return r, list
end

-- v8: the homework this student still has to hand in (the study screen). The raw answer: Shared/StudyRules
-- parseHomework makes it safe. { linked = false } when not linked.
function Api.homework(userId: number): Result
	return Api.request("homework", { roblox_id = userId }, true)
end

-- Answers for one build. buildId = the purchase id ("ty-<userId>-<upgradeId>"), buildSeconds = the build's full
-- time. Returns the website's TOTAL cut for this build so far (answers = {} just reads it).
function Api.speedup(userId: number, buildId: string, buildSeconds: number, answers: { { question_id: string, choice: number? } }): (Result, number?)
	local r = Api.request("speedup", {
		roblox_id = userId,
		build_id = buildId,
		build_seconds = math.clamp(math.floor(buildSeconds), 1, 2592000),
		answers = answers,
	})
	if r.ok and type(r.data) == "table" then
		return r, num(r.data.cut_seconds)
	end
	return r, nil
end

-- ---------------------------------------------------------------- coins (v3)
-- A refusal (ok = false, including not_linked) never gives anything; ok = true always does, duplicate or not.

-- tokens -> coins. requestId (8-64 characters A-Za-z0-9_-) makes a retried or double-clicked convert count once.
-- Returns the new balance and the coins this conversion gave.
function Api.convert(userId: number, tokens: number, requestId: string): (Result, Balance?, number?)
	local r = Api.request("convert", { roblox_id = userId, tokens = tokens, request_id = requestId })
	if r.ok then
		local converted = type(r.data) == "table" and r.data.converted
		return r, Api.normalizeBalance(r.data), if type(converted) == "table" then num(converted.coins) else nil
	end
	return r, nil, nil
end

-- Spend coins (tycoon upgrades, pets; tokens are only ever spent through minigame_start). amount 1-5000,
-- item "tycoon:<id>" / "pet:<id>", requestId 4-100 characters. Same requestId twice = charged once.
function Api.spend(userId: number, currency: "coins", amount: number, item: string, requestId: string): (Result, Balance?)
	local r = Api.request("spend", {
		roblox_id = userId,
		currency = currency,
		amount = amount,
		item = item,
		request_id = requestId,
	})
	if r.ok then
		return r, Api.normalizeBalance(r.data)
	end
	return r, nil
end

-- Phase 6: tycoon stages complete and the best pet owned; the website works the multipliers out itself
-- (game_set_boost in 0041_game_boosts.sql) and applies them before its caps.
-- ---------------------------------------------------------------- v6: milestones, answers, duels, boards

export type MilestoneReward = { duplicate: boolean, xp: number, coins: number, title: string? }

-- A one-off milestone (tycoon_complete, as_one_year): the WEBSITE decides the reward and pays it once per student,
-- for good; asking again answers duplicate = true. Refusals come back in r.code: "not_yet" (as_one_year before
-- the date: ask again on a later visit), "not_eligible" (not on AS, or a tutor: don't ask again), "not_linked".
function Api.milestone(userId: number, milestone: string): (Result, MilestoneReward?)
	local r = Api.request("milestone", { roblox_id = userId, milestone = milestone, request_id = "ms-" .. userId .. "-" .. milestone })
	if not r.ok or type(r.data) ~= "table" then
		return r, nil
	end
	return r, {
		duplicate = r.data.duplicate == true,
		xp = num(r.data.xp) or 0,
		coins = num(r.data.coins) or 0,
		title = if type(r.data.title) == "string" then r.data.title else nil,
	}
end

Api.MaxAnswersPerCall = 60

-- Answers from any question round: the website checks them, pays 5 XP a right one (daily cap, no coins) and puts
-- wrong ones on the student's Mistakes page labelled with `game` (quiz_battle, obby, duel_arena, ...). Each question
-- counts once per player per match_id, so retries and split calls are safe. Sent in calls of at most 60 answers.
function Api.quizAnswers(userId: number, matchId: string, answers: { Answer }, game: string?): Result
	local last: Result = { ok = true, status = 200, data = nil }
	for first = 1, math.max(1, #answers), Api.MaxAnswersPerCall do
		local part = table.move(answers, first, math.min(#answers, first + Api.MaxAnswersPerCall - 1), 1, {})
		last = Api.request("quiz_answers", { roblox_id = userId, match_id = matchId, game = game, answers = part })
		if not last.ok then
			break
		end
	end
	return last
end

-- A Duel Arena result: exactly 2 players, at most one won = true (both false = a draw). The website pays the
-- result only (a counted win 20 XP, a draw 10, a loss 0; at most 5 counted duels a day, 3 against one opponent);
-- right answers earn their XP through quiz_answers. The same match_id twice records it once.
function Api.duelResult(matchId: string, players: { { [string]: any } }): Result
	return Api.request("duel_result", { match_id = matchId, players = players })
end

export type BoardRow = { rank: number, userId: number?, title: string?, level: number?, prestige: number?, xp: number, testName: string? }
export type BoardPage = { board: string, resetsAt: number?, rows: { BoardRow } }

-- The website's leaderboard ("alltime" or "weekly"), the one board the game and the website share. Rows carry no
-- names: show each row's Roblox name from its userId (nil = a student who hasn't linked the game).
function Api.leaderboard(board: "alltime" | "weekly", limit: number): (Result, BoardPage?)
	local r = Api.request("leaderboard", { board = board, limit = math.clamp(math.floor(limit), 1, 50) })
	if not r.ok or type(r.data) ~= "table" then
		return r, nil
	end
	local rows: { BoardRow } = {}
	for i, row in (if type(r.data.rows) == "table" then r.data.rows else {}) do
		if type(row) == "table" then
			table.insert(rows, {
				rank = num(row.rank) or i,
				userId = num(row.roblox_id),
				title = if type(row.title) == "string" then row.title else nil,
				level = num(row.level),
				prestige = num(row.prestige),
				xp = num(row.xp) or 0,
				testName = if Api.isMock() and type(row.test_name) == "string" then row.test_name else nil, -- test mode's made-up rows
			})
		end
	end
	return r, { board = board, resetsAt = isoToUnix(r.data.resets_at), rows = rows }
end

function Api.setBoost(userId: number, stages: number, pet: string?): (Result, number?, number?)
	local r = Api.request("boost", { roblox_id = userId, stages = stages, pet = pet or "" })
	if r.ok and type(r.data) == "table" then
		return r, num(r.data.xp_mult, r.data.xpMult), num(r.data.coin_mult, r.data.coinMult)
	end
	return r, nil, nil
end

return Api
