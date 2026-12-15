--!strict
-- The game's only door to the website: HTTPS calls to the Vercel API (never to the database).
-- Runs on the server only; players' computers can't see this script or the key.
--
-- Website API version 4 (docs/ROBLOX-API.md on the website branch): one route, POST <url>/api/game, with the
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

local MockBackend = require(script.Parent.MockBackend)

local Api = {}

Api.Path = "/api/game"
Api.KeyHeader = "x-game-key"
Api.Actions = {
	ping = true, -- {} -> { ok, api, db, time }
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
	-- PROPOSED, not on the website yet (only the test-mode fake website answers them; see Api.Live):
	notes = true, -- { roblox_id, count 1-20 } -> { linked, notes = { { id, topic, text, from_tutor } } }
	milestone = true, -- Phase 9: { roblox_id, milestone, request_id } -> { ok, duplicate, xp, coins } (the website picks the reward)
	duel_result = true, -- Phase 9: { match_id, players = { { roblox_id, right, health_left, won } } } -> { ok, duplicate, players = { { roblox_id, linked, xp } } }
	quiz_answers = true, -- Phase 9: { roblox_id, match_id, answers } -> { linked, right, wrong, xp } (XP + mistakes tab, no coins)
}
-- Set each to true once the website answers that action. Until then only test mode calls it.
Api.Live = {
	notes = false,
	milestone = false,
	quiz_answers = false,
	duel_result = false,
}
Api.NotesLive = Api.Live.notes

-- may the game call this proposed action now? (always in test mode)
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

export type Balance = {
	linked: boolean,
	name: string?,
	coins: number,
	tokens: number,
	tier: string?, -- "O", "AS" or "A" (A Level, A2 = fast track)
	daysEnrolled: number,
	convertStep: number?,
	convertRate: number?, -- coins per token
	convertMax: number?, -- most tokens they can convert right now (weekly coin cap)
	theme: { [string]: any }?, -- the GUI theme picked on the website: { name, background, surface, accent, text } ("#RRGGBB")
	xp: number?, -- all-time website XP (the all-time leaderboard)
	weekXp: number?, -- XP earned this week, from Monday 00:00 UTC (PROPOSED profile field `week_xp`: the weekly board)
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
			if not ok and status ~= 200 and status ~= 0 then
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

local function isoToUnix(s: any): number?
	if type(s) ~= "string" then
		return nil
	end
	local ok, dt = pcall(function()
		return DateTime.fromIsoDate(s)
	end)
	if ok and dt then
		return dt.UnixTimestamp
	end
	return nil
end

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

	return {
		linked = linked == true,
		name = if type(p.name) == "string" then p.name elseif type(p.display_name) == "string" then p.display_name else nil,
		coins = num(p.coins) or 0,
		tokens = tokens or 0,
		tier = if type(p.tier) == "string" then p.tier else nil,
		daysEnrolled = days or 0,
		convertStep = num(convert.convert_step, convert.step, convert.convert_step_tokens),
		convertRate = num(convert.convert_rate, convert.rate, convert.convert_coins_per_token),
		convertMax = num(convert.convert_max, convert.max),
		theme = if type(p.theme) == "table" then p.theme :: any else nil,
		xp = num(p.xp, p.total_xp),
		weekXp = num(p.week_xp, p.xp_week, p.weekly_xp),
		siteTitle = if type(p.title) == "string" and p.title ~= "" then p.title else nil,
	}
end

-- ---------------------------------------------------------------- calls (v2)

-- is everything set up? { ok, api, db, time }; a 503 means the website's SQL update isn't installed
function Api.ping(): Result
	return Api.request("ping", {})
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
function Api.questions(userId: number, count: number, quick: boolean?): Result
	return Api.request("questions", { roblox_id = userId, count = math.clamp(math.floor(count), 1, 20) }, quick)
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
function Api.minigameStart(matchId: string, mode: string, players: { { userId: number, team: number? } }): (Result, Match?)
	local list = {}
	for _, p in players do
		table.insert(list, { roblox_id = p.userId, team = if mode == "team" then p.team else nil })
	end
	local r = Api.request("minigame_start", { match_id = matchId, mode = mode, players = list })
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

export type SpeedupQuestion = { id: string, kind: string, prompt: string, options: { string }, correct: number, explanation: string?, topic: string? }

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
			})
		end
	end
	return r, list
end

export type Note = { topic: string?, text: string }

-- Study notes for the book's flipping pages: the student's own notes and their tutor's shared notes (proposed).
function Api.notes(userId: number, count: number): (Result, { Note }?)
	local r = Api.request("notes", { roblox_id = userId, count = math.clamp(math.floor(count), 1, 20) })
	if not r.ok or type(r.data) ~= "table" or r.data.linked == false then
		return r, nil
	end
	local list: { Note } = {}
	for _, n in (if type(r.data.notes) == "table" then r.data.notes else {}) do
		if type(n) == "table" and type(n.text) == "string" and n.text ~= "" then
			table.insert(list, { topic = if type(n.topic) == "string" then n.topic else nil, text = n.text })
		end
	end
	return r, list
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
-- ---------------------------------------------------------------- Phase 9 (PROPOSED actions)

export type MilestoneReward = { already: boolean, xp: number, coins: number }

-- A one-off milestone (tycoon_complete, as_one_year): the WEBSITE decides the reward and pays it once per student
-- (request_id "ms-<userId>-<milestone>" makes a repeat harmless).
function Api.milestone(userId: number, milestone: string): (Result, MilestoneReward?)
	local r = Api.request("milestone", { roblox_id = userId, milestone = milestone, request_id = "ms-" .. userId .. "-" .. milestone })
	if not r.ok or type(r.data) ~= "table" then
		return r, nil
	end
	return r, { already = r.data.duplicate == true or r.data.already == true, xp = num(r.data.xp) or 0, coins = num(r.data.coins) or 0 }
end

-- Quiz Battle answers: the website checks them, gives XP for right ones (daily cap, no coins) and adds wrong ones to
-- the mistakes tab. The same match_id twice counts once.
function Api.quizAnswers(userId: number, matchId: string, answers: { Answer }): Result
	return Api.request("quiz_answers", { roblox_id = userId, match_id = matchId, answers = answers })
end

-- A Duel Arena result for the website's duel results (proposed): the same match_id twice records it once.
function Api.duelResult(matchId: string, players: { { [string]: any } }): Result
	return Api.request("duel_result", { match_id = matchId, players = players })
end

function Api.setBoost(userId: number, stages: number, pet: string?): (Result, number?, number?)
	local r = Api.request("boost", { roblox_id = userId, stages = stages, pet = pet or "" })
	if r.ok and type(r.data) == "table" then
		return r, num(r.data.xp_mult, r.data.xpMult), num(r.data.coin_mult, r.data.coinMult)
	end
	return r, nil, nil
end

return Api
