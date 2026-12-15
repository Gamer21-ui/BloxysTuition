--!strict
-- Pure mini-game token rules (no Roblox services), tested in roblox/tests.
--
-- How tokens move:
--   * Each paid player puts in Config.MiniGames.EntryTokens (5). Together that is the pot.
--   * The pot goes to the paid players who placed best: 1v1 and team = winners split it,
--     free-for-all = 1st/2nd/3rd shares (Config.MiniGames.FfaSplit). A draw refunds everyone.
--   * What a player can win is cut to what is left of their daily caps: the mode's cap
--     (1v1 10, team 15, free-for-all 20) and the overall cap (30 a day). Anything over is not paid out.
--   * A player plays "for fun" (no entry, no prize) when they are not linked, have fewer tokens than the
--     entry, have hit a cap, or have already played Config.MiniGames.SameOpponentPaidGames games today
--     against someone in this match. A game only pays if at least two opponents are paid.
--   * Mini-game winnings are never boosted (no pets, no stage bonus). Nothing here calls Boosts.

local Config = require(script.Parent.Config)

local Rules = {}

export type Daily = {
	won: number, -- tokens won today, all modes
	modes: { [string]: number }, -- tokens won today per mode
	vs: { [string]: number }, -- games played today against each opponent (by user id as text)
}

export type Entrant = {
	userId: number,
	linked: boolean,
	tokens: number,
	team: number?, -- 1 or 2 in team mode
	daily: Daily,
}

function Rules.newDaily(): Daily
	return { won = 0, modes = {}, vs = {} }
end

-- "YYYY-MM-DD" of the mini-game day that `now` (unix seconds) falls in.
function Rules.dayKey(now: number): string
	local t = os.date("!*t", now + Config.MiniGames.DayStartUtcOffsetHours * 3600) :: any
	return string.format("%04d-%02d-%02d", t.year, t.month, t.day)
end

-- tokens this player can still win today in this mode
function Rules.roomLeft(daily: Daily, mode: string): number
	local modeCfg = Config.MiniGames.Modes[mode]
	assert(modeCfg, "unknown mode " .. mode)
	local modeRoom = modeCfg.DailyTokenCap - (daily.modes[mode] or 0)
	local totalRoom = Config.MiniGames.DailyTokenCap - daily.won
	return math.max(0, math.min(modeRoom, totalRoom))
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

-- Why this player cannot play for tokens (nil = they can).
function Rules.unpaidReason(e: Entrant, all: { Entrant }, mode: string): string?
	local modeCfg = Config.MiniGames.Modes[mode]
	if not e.linked then
		return "Link your account to play for tokens"
	end
	if e.tokens < Config.MiniGames.EntryTokens then
		return string.format("You need %d tokens to enter", Config.MiniGames.EntryTokens)
	end
	if e.daily.won >= Config.MiniGames.DailyTokenCap then
		return "You've won today's token limit"
	end
	if (e.daily.modes[mode] or 0) >= modeCfg.DailyTokenCap then
		return "You've won today's " .. modeCfg.Label .. " token limit"
	end
	for _, o in opponentsOf(e, all, modeCfg.Teams) do
		if (e.daily.vs[tostring(o.userId)] or 0) >= Config.MiniGames.SameOpponentPaidGames then
			return "You've played this opponent " .. Config.MiniGames.SameOpponentPaidGames .. " times today"
		end
	end
	return nil
end

-- Decide who plays for tokens. Returns paid set (userId -> true) and reasons for everyone else.
function Rules.decidePaid(entrants: { Entrant }, mode: string): ({ [number]: boolean }, { [number]: string })
	local modeCfg = Config.MiniGames.Modes[mode]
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
	if not Rules.hasPaidOpponents(entrants, paid, modeCfg.Teams) then
		for _, e in entrants do
			if paid[e.userId] then
				paid[e.userId] = nil
				reasons[e.userId] = "Not enough players are playing for tokens, so this one is for fun"
			end
		end
	end
	return paid, reasons
end

-- At least two paid players who are on opposite sides.
function Rules.hasPaidOpponents(entrants: { Entrant }, paid: { [number]: boolean }, teams: boolean): boolean
	if teams then
		local sides: { [number]: boolean } = {}
		local count = 0
		for _, e in entrants do
			if paid[e.userId] and e.team and not sides[e.team] then
				sides[e.team] = true
				count += 1
			end
		end
		return count >= 2
	end
	local n = 0
	for _, e in entrants do
		if paid[e.userId] then
			n += 1
		end
	end
	return n >= 2
end

-- ranking: groups of user ids from best to worst; players in one group tied.
-- Team mode passes the whole winning team as the first group.
-- Returns prize (userId -> tokens won) and refund (userId -> entry given back).
function Rules.payouts(
	mode: string,
	ranking: { { number } },
	paid: { [number]: boolean },
	dailyByUser: { [number]: Daily }
): ({ [number]: number }, { [number]: number })
	local entry = Config.MiniGames.EntryTokens
	local prize: { [number]: number } = {}
	local refund: { [number]: number } = {}

	-- keep only paid players, dropping empty groups
	local groups: { { number } } = {}
	local paidCount = 0
	for _, g in ranking do
		local kept = {}
		for _, id in g do
			if paid[id] then
				table.insert(kept, id)
			end
		end
		if #kept > 0 then
			table.insert(groups, kept)
			paidCount += #kept
		end
	end
	if paidCount == 0 then
		return prize, refund
	end
	-- a draw (everyone tied), or only one paid player left: give the entries back
	if #groups == 1 then
		for _, id in groups[1] do
			refund[id] = entry
		end
		return prize, refund
	end

	local pot = entry * paidCount
	local raw: { [number]: number } = {}
	if mode == "ffa" and paidCount >= 3 then
		local split = if paidCount == 3 then Config.MiniGames.FfaSplitThree else Config.MiniGames.FfaSplit
		local place = 1
		for _, g in groups do
			local share = 0
			for p = place, place + #g - 1 do
				share += split[p] or 0
			end
			for _, id in g do
				raw[id] = math.floor(pot * share / #g)
			end
			place += #g
		end
	else
		-- 1v1, team, or a free-for-all with only two paid players: the best group splits the pot
		for _, id in groups[1] do
			raw[id] = math.floor(pot / #groups[1])
		end
	end

	for id, amount in raw do
		local daily = dailyByUser[id] or Rules.newDaily()
		local capped = math.min(amount, Rules.roomLeft(daily, mode))
		if capped > 0 then
			prize[id] = capped
		end
	end
	return prize, refund
end

-- Update a player's daily record after a game (call for every player, paid or not).
function Rules.record(daily: Daily, mode: string, won: number, opponents: { number }): Daily
	daily.won += won
	daily.modes[mode] = (daily.modes[mode] or 0) + won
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
