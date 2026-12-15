-- Run from the roblox/ folder:  lune run tests/run
-- Tests the pure rule modules (economy maths). Prints one line per failure and a summary.
local load = require("./loader")
local Config = load("Config")
local Catalog = load("TycoonCatalog")
local Tycoon = load("TycoonRules")
local Mini = load("MiniGameRules")
local LinkCode = load("LinkCode")
local Format = load("Format")
local Pets = load("PetCatalog")
local Boost = load("BoostRules")

local passed, failed = 0, 0
local function check(ok: boolean, msg: string)
	if ok then
		passed += 1
	else
		failed += 1
		print("[!] FAILED: " .. msg)
	end
end
local function eq(a: any, b: any, msg: string)
	check(a == b, msg .. " (got " .. tostring(a) .. ", want " .. tostring(b) .. ")")
end

-- ---------------------------------------------------------------- tycoon catalog
eq(Catalog.totalCost(), 8690, "normal track costs 8,690 coins in total")
eq(Tycoon.totalCost(nil), 8690, "rules agree on the normal total")
eq(Tycoon.totalCost("O"), 8690, "O Level pays full price")
eq(Tycoon.totalCost("AS"), 8690, "AS pays full price")
local fast = Tycoon.totalCost("A")
check(fast >= 3400 and fast <= 3600, "fast track is about 3,500 coins (got " .. fast .. ")")
for id, u in Catalog.ById do
	check(Tycoon.cost(id, "A") % Config.Tycoon.PriceStep == 0, id .. ": fast price is a multiple of 5")
	check(Tycoon.cost(id, "A") < u.cost, id .. ": fast price is lower")
	check(u.buildSeconds > 0 and u.buildSeconds <= 3 * 86400, id .. ": timer between 0 and 3 days")
	if u.cost >= 400 then
		check(u.buildSeconds >= 86400, id .. ": big upgrades take at least a day")
	end
end
local week0 = 0
for i, s in Catalog.Stages do
	check(s.weekGate >= week0, "stage gates go up: " .. s.id)
	week0 = s.weekGate
	eq(Tycoon.gateDays(i, "A"), s.weekGate * 7 / 3.5, "fast gate is 3.5x shorter: " .. s.id)
end
eq(Catalog.Stages[1].weekGate, 0, "stage 1 is open from day one")

-- ---------------------------------------------------------------- tycoon rules
local student = { linked = true, tier = "O", daysEnrolled = 0, coins = 1000 }
local state = Tycoon.newState()
check(Tycoon.canBuild(state, "front_path", student), "can build the path on day one")
local ok, why = Tycoon.canBuild(state, "lamp_posts", student)
check(not ok and why == "Build Front Path first", "lamps need the path: " .. tostring(why))
ok, why = Tycoon.canBuild(state, "classroom_floor", student)
check(not ok and string.find(why, "Opens in 14 days") ~= nil, "classroom gated 2 weeks: " .. tostring(why))
ok, why = Tycoon.canBuild(state, "front_path", { linked = false, tier = "O", daysEnrolled = 0, coins = 1000 })
check(not ok and why == "Link your account first", "must be linked")
ok, why = Tycoon.canBuild(state, "notice_board", { linked = true, tier = "O", daysEnrolled = 0, coins = 50 })
check(not ok and why == "Needs 120 coins", "needs the coins: " .. tostring(why))
check(Tycoon.canBuild(state, "notice_board", { linked = true, tier = "A", daysEnrolled = 0, coins = 50 }), "fast track price 50 is enough")

-- stage 2 needs stage 1 finished even after the weeks have passed
local later = { linked = true, tier = "O", daysEnrolled = 30, coins = 5000 }
ok, why = Tycoon.canBuild(state, "classroom_floor", later)
check(not ok and why == "Finish Groundworks first", "stage 2 needs stage 1: " .. tostring(why))
for _, u in Catalog.Stages[1].upgrades do
	state.built[u.id] = 1
end
check(Tycoon.canBuild(state, "classroom_floor", later), "stage 2 opens after 2 weeks + stage 1")
-- fast track: 2 weeks / 3.5 = 4 days
check(not Tycoon.canBuild(state, "classroom_floor", { linked = true, tier = "A", daysEnrolled = 3.9, coins = 5000 }), "fast: not at 3.9 days")
check(Tycoon.canBuild(state, "classroom_floor", { linked = true, tier = "A", daysEnrolled = 4, coins = 5000 }), "fast: open at 4 days")

-- builders busy
table.insert(state.building, { id = "classroom_floor", startedAt = 0, finishAt = 7200, duration = 7200, cut = 0 })
ok, why = Tycoon.canBuild(state, "smart_board", later)
check(not ok, "one build at a time")
ok, why = Tycoon.canBuild(state, "classroom_floor", later)
check(not ok and why == "Already being built", "can't buy the same thing twice")

-- timer cut: at most half
local b = { id = "x", startedAt = 0, finishAt = 86400, duration = 86400, cut = 0 }
eq(Tycoon.cutTimer(b, 3600, 0), 3600, "cut 1 hour")
eq(Tycoon.cutTimer(b, 86400, 0), 43200 - 3600, "cut stops at half")
eq(b.finishAt, 43200, "finish moved to the halfway point")
eq(Tycoon.cutTimer(b, 60, 0), 0, "no more cuts after half")
local b2 = { id = "y", startedAt = 0, finishAt = 100, duration = 1000, cut = 0 }
eq(Tycoon.cutTimer(b2, 500, 50), 50, "cut never goes past now")
eq(#Tycoon.finished({ built = {}, building = { b2 } }, 50), 1, "build finishes when the timer runs out")

-- merge keeps built and the earliest build
local m = Tycoon.merge(
	{ built = { a = 5 }, building = { { id = "b", startedAt = 1, finishAt = 100, duration = 99, cut = 0 } } },
	{ built = { b = 9 }, building = { { id = "c", startedAt = 2, finishAt = 50, duration = 48, cut = 0 } } }
)
check(m.built.a == 5 and m.built.b == 9 and #m.building == 1 and m.building[1].id == "c", "merge: built beats building")

-- ---------------------------------------------------------------- mini-game rules
local function entrant(id, tokens, daily, team)
	return { userId = id, linked = true, tokens = tokens, team = team, daily = daily or Mini.newDaily() }
end
local paid, reasons = Mini.decidePaid({ entrant(1, 20), entrant(2, 20) }, "1v1")
check(paid[1] and paid[2], "1v1: both paid")
paid, reasons = Mini.decidePaid({ entrant(1, 20), entrant(2, 4) }, "1v1")
check(not paid[1] and not paid[2], "1v1: if one can't pay, it's for fun for both")
check(reasons[2] == "You need 5 tokens to enter", "reason for too few tokens")
local d3 = Mini.newDaily()
d3.vs["2"] = 3
paid, reasons = Mini.decidePaid({ entrant(1, 20, d3), entrant(2, 20) }, "1v1")
check(not paid[1] and not paid[2], "no tokens after 3 games against the same opponent")
local d2 = Mini.newDaily()
d2.vs["2"] = 2
paid = Mini.decidePaid({ entrant(1, 20, d2), entrant(2, 20) }, "1v1")
check(paid[1] and paid[2], "the 3rd game still pays")
local capped = Mini.newDaily()
capped.won = 30
paid, reasons = Mini.decidePaid({ entrant(1, 20, capped), entrant(2, 20), entrant(3, 20) }, "ffa")
check(not paid[1] and paid[2] and paid[3], "ffa: capped player plays for fun, others still paid")
local unlinked = entrant(4, 50)
unlinked.linked = false
paid = Mini.decidePaid({ unlinked, entrant(5, 50) }, "1v1")
check(not paid[4] and not paid[5], "unlinked players never pay")

-- team: same team counts as teammates, not opponents
local dt = Mini.newDaily()
dt.vs["2"] = 5 -- played lots with teammate 2: fine
paid = Mini.decidePaid({ entrant(1, 20, dt, 1), entrant(2, 20, nil, 1), entrant(3, 20, nil, 2), entrant(4, 20, nil, 2) }, "team")
check(paid[1] and paid[2] and paid[3] and paid[4], "team: teammates don't count as opponents")
paid = Mini.decidePaid({ entrant(1, 20, nil, 1), entrant(2, 20, nil, 1), entrant(3, 2, nil, 2), entrant(4, 2, nil, 2) }, "team")
check(not paid[1] and not paid[2], "team: needs a paid player on each side")

-- payouts
local all = { [1] = true, [2] = true }
local prize, refund = Mini.payouts("1v1", { { 1 }, { 2 } }, all, {})
eq(prize[1], 10, "1v1 winner takes the pot of 10")
eq(prize[2], nil, "1v1 loser gets nothing")
prize, refund = Mini.payouts("1v1", { { 1, 2 } }, all, {})
check(refund[1] == 5 and refund[2] == 5 and next(prize) == nil, "draw refunds both")
local half = Mini.newDaily()
half.modes["1v1"] = 6
half.won = 6
prize = Mini.payouts("1v1", { { 1 }, { 2 } }, all, { [1] = half })
eq(prize[1], 4, "1v1 win cut to what's left of the 10 cap")
local near = Mini.newDaily()
near.won = 28
prize = Mini.payouts("ffa", { { 1 }, { 2 }, { 3 }, { 4 } }, { [1] = true, [2] = true, [3] = true, [4] = true }, { [1] = near })
eq(prize[1], 2, "overall cap of 30 a day")
eq(prize[2], 6, "ffa 2nd of 4: 30% of 20")
eq(prize[3], 4, "ffa 3rd of 4: 20% of 20")
eq(prize[4], nil, "ffa 4th: nothing")
prize = Mini.payouts("ffa", { { 1 }, { 2 }, { 3 }, { 4 }, { 5 }, { 6 }, { 7 }, { 8 } },
	{ [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true }, {})
eq(prize[1], 20, "ffa 1st of 8: 50% of 40 = 20 (the ffa cap)")
prize = Mini.payouts("ffa", { { 1, 2 }, { 3 }, { 4 } }, { [1] = true, [2] = true, [3] = true, [4] = true }, {})
eq(prize[1], 8, "ffa tie for 1st shares 1st+2nd: (50%+30%)/2 of 20")
eq(prize[3], 4, "ffa 3rd after a tie gets 3rd share")
prize = Mini.payouts("ffa", { { 9 }, { 1 }, { 2 }, { 3 } }, { [1] = true, [2] = true, [3] = true }, {})
eq(prize[1], 9, "unpaid winner is skipped: best paid player gets 1st share of 3 (60% of 15)")
eq(prize[9], nil, "unpaid player wins nothing")
local teamPaid = { [1] = true, [2] = true, [3] = true, [4] = true }
prize = Mini.payouts("team", { { 1, 2 }, { 3, 4 } }, teamPaid, {})
check(prize[1] == 10 and prize[2] == 10 and prize[3] == nil, "2v2 winners split 20")
prize = Mini.payouts("team", { { 1, 2, 3, 4 }, { 5, 6, 7, 8 } },
	{ [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true }, {})
eq(prize[1], 10, "4v4 winners split 40")

-- record
local rec = Mini.record(Mini.newDaily(), "1v1", 10, { 2 })
check(rec.won == 10 and rec.modes["1v1"] == 10 and rec.vs["2"] == 1, "record keeps today's totals")
eq(Mini.roomLeft(rec, "1v1"), 0, "1v1 cap reached")
eq(Mini.roomLeft(rec, "ffa"), 20, "ffa still has room")
eq(Mini.dayKey(0), "1970-01-01", "day key")

-- ---------------------------------------------------------------- link codes
eq((LinkCode.check(" ab-c 234 ")), "ABC234", "code tidied")
check(LinkCode.check("ABC23") == nil, "too short")
check(LinkCode.check("ABCO12") == nil, "O and 1 are never in codes")
check(LinkCode.check(nil) == nil, "nothing typed")

-- ---------------------------------------------------------------- boosts (phase 6)
local curve = { [0] = 1, 1.05, 1.25, 1.5, 1.75, 2.0, 2.25, 2.5 }
for n = 0, 7 do
	local xp, coins = Boost.compute(n, {})
	eq(xp, curve[n], "stage curve at " .. n .. " stages")
	eq(coins, math.floor((1 + (curve[n] - 1) / 4) * 1000 + 0.5) / 1000, "coins get a quarter of the bonus at " .. n)
end
local xp, coins = Boost.compute(7, {})
eq(coins, 1.375, "complete school: 1.375x coins")
xp, coins = Boost.compute(-3, {})
eq(xp, 1, "negative stages clamp to 0")
eq(Boost.compute(99, {}), 2.5, "too many stages clamp to complete")
local pet
xp, coins, pet = Boost.compute(2, { owl = 1, bookworm = 1 })
eq(pet, "owl", "best pet counts")
eq(xp, 1.35, "pets don't stack: 1.25 + 0.10")
xp, coins = Boost.compute(7, { dragon = 1 })
eq(xp, 2.75, "ceiling: 2.5 + 0.5 is cut to 2.75")
eq(coins, 1.438, "coins at the XP ceiling: 1 + 1.75 / 4")
check(coins <= Config.Boosts.MaxCoins, "coins never over the ceiling")
xp = Boost.compute(0, { nope = 1 })
eq(xp, 1, "unknown pets give nothing")
for _, p in Pets.List do
	check(p.cost > 0 and p.xpBonus > 0 and p.xpBonus <= 0.5, p.id .. ": sensible pet")
end
local full = Tycoon.newState()
eq(Tycoon.stagesComplete(full), 0, "new school: 0 stages")
for _, u in Catalog.Stages[1].upgrades do
	full.built[u.id] = 1
end
eq(Tycoon.stagesComplete(full), 1, "groundworks built: 1 stage")
for _, u in Catalog.Stages[3].upgrades do
	full.built[u.id] = 1
end
eq(Tycoon.stagesComplete(full), 1, "stages count in order")
for id in Catalog.ById do
	full.built[id] = 1
end
eq(Tycoon.stagesComplete(full), 7, "everything built: 7 stages")

-- ---------------------------------------------------------------- format
eq(Format.duration(93784), "1d 2h", "duration days")
eq(Format.duration(75), "1m 15s", "duration minutes")
eq(Format.number(8690), "8,690", "number with comma")
eq(Format.number(1234567), "1,234,567", "big number")
eq(Format.number(999), "999", "small number")

print(string.format("%s %d passed, %d failed", if failed == 0 then "[OK]" else "[!]", passed, failed))
if failed > 0 then
	error("tests failed")
end
