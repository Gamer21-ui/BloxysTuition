--!strict
-- Pure mini-game token rules (no Roblox services), tested in roblox/tests.
-- Since API v2 the WEBSITE applies these (minigame_start / minigame_finish, docs/ROBLOX-API.md on the website
-- branch); this module mirrors them for the Studio test mode (MockBackend) and the tests. Keep them in step.
--
--   * Every player who can still win something pays Config.MiniGames.EntryTokens (5) into the pot. The others play
--     for nothing, with a reason code: not_linked, daily_cap, repeat_opponent, no_tokens.
--   * One side wins: the whole winning team, or the one winner of a 1v1 / free-for-all. No winners = a draw:
--     everyone who paid gets their entry back.
--   * The winners who paid share the pot equally. Each gets at most the game cap (1v1 10, team 15, ffa 20) and at
--     most what is left of their 30 a day, but always at least their own entry back. The rest is gone, so
--     mini-games never create tokens.
--   * Mini-game winnings are never boosted (no pets, no stage bonus). Nothing here calls Boosts.

local Config = require(script.Parent.Config)

local Rules = {}

export type Daily = {
	won: number, -- tokens won today, all modes
	vs: { [string]: number }, -- games played today against each opponent (by user id as text)
}

export type Entrant = {
	userId: number,
	linked: boolean,
	tokens: number,
	team: number?, -- team games only
	daily: Daily,
}

-- what the student sees for each reason code the website sends
Rules.ReasonText = {
	not_linked = "Link your account to play for tokens",
	not_student = "Tutors play just for fun",
	free_game = "Mini-games are just for fun right now",
	daily_cap = "You've won today's token limit",
	repeat_opponent = "You've played these players " .. Config.MiniGames.SameOpponentPaidGames .. " times today",
	no_tokens = "You need " .. Config.MiniGames.EntryTokens .. " tokens to enter",
} :: { [string]: string }

function Rules.reasonText(code: any): string?
	if code == nil then
		return nil
	end
	return Rules.ReasonText[code] or "This one is just for fun"
end

function Rules.newDaily(): Daily
	return { won = 0, vs = {} }
end

-- "YYYY-MM-DD" of the mini-game day that `now` (unix seconds) falls in.
function Rules.dayKey(now: number): string
	local t = os.date("!*t", now + Config.MiniGames.DayStartUtcOffsetHours * 3600) :: any
	return string.format("%04d-%02d-%02d", t.year, t.month, t.day)
end

-- the most this player can win in one game of this mode right now
function Rules.roomLeft(daily: Daily, mode: string): number
	local modeCfg = Config.MiniGames.Modes[mode]
	assert(modeCfg, "unknown mode " .. mode)
	return math.max(0, math.min(modeCfg.GameTokenCap, Config.MiniGames.DailyTokenCap - daily.won))
end

local function opponentsOf(e: Entrant, all: { Entrant }, teams: boolean): { Entrant }
	local list = {}
	for _, o in all do
		if o.userId ~= e.userId and not (teams and o.team ~= nil and o.team == e.team) then
			table.insert(list, o)
		end
	end
	return list
end

-- Why this player plays for nothing (a reason code), or nil when they pay the entry.
function Rules.unpaidReason(e: Entrant, all: { Entrant }, mode: string): string?
	local modeCfg = Config.MiniGames.Modes[mode]
	if not e.linked then
		return "not_linked"
	end
	if Config.MiniGames.DailyTokenCap - e.daily.won < Config.MiniGames.EntryTokens then
		return "daily_cap"
	end
	local opponents = opponentsOf(e, all, modeCfg.Teams)
	local repeated = #opponents > 0
	for _, o in opponents do
		if (e.daily.vs[tostring(o.userId)] or 0) < Config.MiniGames.SameOpponentPaidGames then
			repeated = false
			break
		end
	end
	if repeated then
		return "repeat_opponent"
	end
	if e.tokens < Config.MiniGames.EntryTokens then
		return "no_tokens"
	end
	return nil
end

-- Who pays the entry. Returns the paid set (userId -> true) and reason codes for everyone else.
function Rules.decidePaid(entrants: { Entrant }, mode: string): ({ [number]: boolean }, { [number]: string })
	local paid: { [number]: boolean } = {}
	local reasons: { [number]: string } = {}
	for _, e in entrants do
		local why = Rules.unpaidReason(e, entrants, mode)
		if why then
			reasons[e.userId] = why
		else
			paid[e.userId] = true
		end
	end
	return paid, reasons
end

-- winners: the whole winning team, or the one winner; {} = a draw.
-- Returns prize (userId -> tokens paid out, entry included) and refund (userId -> entry given back on a draw).
function Rules.payouts(
	mode: string,
	winners: { number },
	paid: { [number]: boolean },
	dailyByUser: { [number]: Daily }
): ({ [number]: number }, { [number]: number })
	local entry = Config.MiniGames.EntryTokens
	local prize: { [number]: number } = {}
	local refund: { [number]: number } = {}
	if #winners == 0 then
		for id in paid do
			refund[id] = entry
		end
		return prize, refund
	end
	local paidCount = 0
	for _ in paid do
		paidCount += 1
	end
	local paidWinners = {}
	for _, id in winners do
		if paid[id] then
			table.insert(paidWinners, id)
		end
	end
	if #paidWinners == 0 then
		return prize, refund
	end
	local share = math.floor(entry * paidCount / #paidWinners)
	for _, id in paidWinners do
		local room = Rules.roomLeft(dailyByUser[id] or Rules.newDaily(), mode)
		prize[id] = math.max(entry, math.min(share, room))
	end
	return prize, refund
end

-- The winners for a finished game. ranking: groups of user ids from best to worst (one group = tied).
-- Team games: the team of the best-placed player. 1v1 / ffa: the single best player; a tie for first is a draw.
function Rules.winners(ranking: { { number } }, teams: { [number]: number }?): { number }
	local first = ranking[1]
	if not first or #first == 0 or #ranking < 2 then
		return {}
	end
	if teams then
		local side = teams[first[1]]
		for _, id in first do
			if teams[id] ~= side then
				return {} -- both teams tied
			end
		end
		local list = {}
		for id, t in teams do
			if t == side then
				table.insert(list, id)
			end
		end
		table.sort(list)
		return list
	end
	if #first > 1 then
		return {}
	end
	return { first[1] }
end

-- Update a player's daily record after a game (call for every player, paid or not).
function Rules.record(daily: Daily, won: number, opponents: { number }): Daily
	daily.won += won
	for _, id in opponents do
		local k = tostring(id)
		daily.vs[k] = (daily.vs[k] or 0) + 1
	end
	return daily
end

-- Split a list of players into two teams as evenly as possible.
function Rules.splitTeams(userIds: { number }): { [number]: number }
	local teams: { [number]: number } = {}
	for i, id in userIds do
		teams[id] = if i % 2 == 1 then 1 else 2
	end
	return teams
end

return Rules
