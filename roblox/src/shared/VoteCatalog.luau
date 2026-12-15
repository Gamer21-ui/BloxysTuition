--!strict
-- Monthly vote: each calendar month (UTC) players vote for one of three items. Next month, anyone who plays can
-- claim last month's winner for free and keep it for good. Only looks (titles and trails, see Titles.luau);
-- nothing to buy, no tokens, no Robux.
--
-- Pick a month's three items by adding a line to Ballots, e.g.  ["2027-02"] = { "night_owl", "ember_trail", "bookworm" },
-- Months without a line rotate through Pool.
local Titles = require(script.Parent.Titles)

local VoteCatalog = {}

VoteCatalog.Pool = { "night_owl", "aurora_trail", "bookworm", "ember_trail", "quiz_whiz", "starlight_trail", "comeback_kid", "ink_trail" }

VoteCatalog.Ballots = {
	-- ["2027-01"] = { "night_owl", "aurora_trail", "bookworm" },
} :: { [string]: { string } }

VoteCatalog.Choices = 3
VoteCatalog.LinkedOnly = true -- only linked students vote (one real student, one vote)

-- "YYYY-MM" for a unix time, in UTC
function VoteCatalog.monthKey(t: number): string
	local d = os.date("!*t", t) :: any
	return string.format("%04d-%02d", d.year, d.month)
end

local function parse(key: string): (number, number)
	local y, m = string.match(key, "^(%d%d%d%d)%-(%d%d)$")
	assert(y and m, "bad month key " .. key)
	return tonumber(y) :: number, tonumber(m) :: number
end

function VoteCatalog.prevMonth(key: string): string
	local y, m = parse(key)
	if m == 1 then
		return string.format("%04d-12", y - 1)
	end
	return string.format("%04d-%02d", y, m - 1)
end

-- the three item ids on a month's ballot
function VoteCatalog.ballot(key: string): { string }
	local fixed = VoteCatalog.Ballots[key]
	if fixed then
		return fixed
	end
	local y, m = parse(key)
	local index = y * 12 + (m - 1)
	local n = #VoteCatalog.Pool
	local out = {}
	for k = 0, VoteCatalog.Choices - 1 do
		table.insert(out, VoteCatalog.Pool[(index * VoteCatalog.Choices + k) % n + 1])
	end
	return out
end

function VoteCatalog.onBallot(key: string, itemId: string): boolean
	return table.find(VoteCatalog.ballot(key), itemId) ~= nil
end

-- the winner of a finished month: most votes; a tie goes to the one listed first; no votes, no winner
function VoteCatalog.winner(key: string, tally: { [string]: number }?): string?
	local best: string? = nil
	local bestVotes = 0
	for _, id in VoteCatalog.ballot(key) do
		local v = (tally or {})[id] or 0
		if v > bestVotes then
			best, bestVotes = id, v
		end
	end
	return best
end

function VoteCatalog.item(id: string): Titles.Item?
	return Titles.ById[id]
end

return VoteCatalog
