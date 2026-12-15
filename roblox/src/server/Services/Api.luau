--!strict
-- The game's only door to the website: HTTPS calls to the Vercel API (never to the database).
-- Runs on the server only; players' computers can't see this script or the key.
--
-- Everything you may need to adjust when the website side lands is at the top:
--   * Api.Routes      paths of each call
--   * Api.KeyHeader   name of the shared-secret header
--   * the normalize* functions, which turn the website's JSON into what the game uses,
--     accepting a few likely field names so small renames on the website don't break the game.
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

Api.Routes = {
	link = "/api/roblox/link", -- { roblox_id, code }
	balance = "/api/roblox/balance", -- { roblox_id }
	convert = "/api/roblox/convert", -- { roblox_id, tokens, request_id }
	spend = "/api/roblox/spend", -- { roblox_id, currency, amount, item, request_id }
	minigame = "/api/roblox/minigame", -- { roblox_id, match_id, mode, game, place, paid, tokens, refund, opponents, request_id }
	boost = "/api/roblox/boost", -- { roblox_id, stages, pet } -> { xp_mult, coin_mult } (Phase 6, SQL game_set_boost)
}
Api.KeyHeader = "x-game-key"
Api.Timeout = 15
Api.Retries = 2 -- extra tries on network errors, 429 and 5xx (all writes carry a request_id, so retrying is safe)

export type Result = {
	ok: boolean, -- the call reached the website and it said yes
	status: number, -- HTTP status (0 = network error)
	data: { [string]: any }?,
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

local function friendlyError(status: number, data: { [string]: any }?): string
	local msg = data and (data.error or data.message)
	if type(msg) == "string" and #msg > 0 and #msg < 200 then
		return msg
	end
	if status == 0 then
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

function Api.request(route: string, body: { [string]: any }): Result
	local s = settings()
	if s.mock then
		local ok, status, data = MockBackend.handle(route, body)
		return { ok = ok, status = status, data = data, error = if ok then nil else friendlyError(status, data) }
	end
	if not s.url or not s.key then
		return { ok = false, status = 0, data = nil, error = "The website link isn't set up yet." }
	end
	local path = Api.Routes[route]
	assert(path, "unknown API route " .. route)
	local fullUrl: any = if type(s.url) == "string" then s.url .. path else s.url:AddSuffix(path)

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
		local data: { [string]: any }? = nil
		if okCall and response then
			status = response.StatusCode
			local okJson, decoded = pcall(function()
				return HttpService:JSONDecode(response.Body :: string)
			end)
			if okJson and type(decoded) == "table" then
				data = decoded
			end
		else
			warn("[Api] " .. route .. " failed: " .. tostring(response))
		end

		local retryable = status == 0 or status == 429 or status >= 500
		if retryable and attempt <= Api.Retries then
			task.wait(0.5 * 2 ^ attempt)
		else
			-- 2xx with { ok = false } is the website saying no (wrong code, not enough tokens, ...)
			local ok = status >= 200 and status < 300 and not (data ~= nil and (data :: any).ok == false)
			return {
				ok = ok,
				status = status,
				data = data,
				error = if ok then nil else friendlyError(status, data),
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
	}
end

-- ---------------------------------------------------------------- calls

function Api.link(userId: number, code: string): (Result, Balance?)
	local r = Api.request("link", { roblox_id = userId, code = code })
	if r.ok then
		return r, Api.normalizeBalance(r.data)
	end
	return r, nil
end

function Api.balance(userId: number): (Result, Balance?)
	local r = Api.request("balance", { roblox_id = userId })
	if r.ok then
		return r, Api.normalizeBalance(r.data)
	end
	return r, nil
end

-- Phase 6: tells the website how many tycoon stages are complete and the best pet owned. The website
-- works the multipliers out itself (game_set_boost in 0041_game_boosts.sql) and applies them before its caps.
function Api.setBoost(userId: number, stages: number, pet: string?): (Result, number?, number?)
	local r = Api.request("boost", { roblox_id = userId, stages = stages, pet = pet or "" })
	if r.ok and r.data then
		return r, num(r.data.xp_mult, r.data.xpMult), num(r.data.coin_mult, r.data.coinMult)
	end
	return r, nil, nil
end

-- tokens -> coins. requestId makes a retried or double-clicked convert count once.
function Api.convert(userId: number, tokens: number, requestId: string): (Result, Balance?)
	local r = Api.request("convert", { roblox_id = userId, tokens = tokens, request_id = requestId })
	if r.ok then
		return r, Api.normalizeBalance(r.data)
	end
	return r, nil
end

-- Spend coins (tycoon) or tokens (mini-game entry). Same requestId twice = charged once
-- (the website answers { ok = true, duplicate = true }).
function Api.spend(userId: number, currency: "coins" | "tokens", amount: number, item: string, requestId: string): (Result, Balance?)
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

export type MiniGameReport = {
	matchId: string,
	mode: string,
	game: string,
	place: number, -- 1 = best
	players: number,
	paid: boolean, -- did they pay the entry
	tokens: number, -- tokens won (already cut to the caps)
	refund: number, -- entry given back (draws, cancelled games)
	opponents: { number }, -- roblox ids of their opponents
}

function Api.reportMiniGame(userId: number, report: MiniGameReport): (Result, Balance?)
	local r = Api.request("minigame", {
		roblox_id = userId,
		match_id = report.matchId,
		mode = report.mode,
		game = report.game,
		place = report.place,
		players = report.players,
		paid = report.paid,
		tokens = report.tokens,
		refund = report.refund,
		opponents = report.opponents,
		request_id = "mg-" .. report.matchId .. "-" .. userId,
	})
	if r.ok then
		return r, Api.normalizeBalance(r.data)
	end
	return r, nil
end

return Api
