-- Run from the roblox/ folder:  lune run tests/run
-- Tests the pure rule modules (economy maths) and the campus layout. Prints one line per failure and a summary.
local load = require("./loader")
local Config = load("Config")
local Catalog = load("TycoonCatalog")
local Tycoon = load("TycoonRules")
local Mini = load("MiniGameRules")
local LinkCode = load("LinkCode")
local Format = load("Format")
local Pets = load("PetCatalog")
local Boost = load("BoostRules")
local Theme = load("Theme")
local Motivation = load("Motivation")
local DayCycle = load("DayCycle")
local Places = load("Places")
local Tracks = load("Tracks")
local Titles = load("Titles")
local VoteCatalog = load("VoteCatalog")
local Boards = load("Boards")
local QuizRules = load("QuizBattleRules")
local QuestionPick = load("QuestionPick")
local GameCatalog = load("MiniGameCatalog")
local IsoTime = load("IsoTime")
local SoundKit = load("SoundKit")
local Owner = load("Owner")
local Scope = load("Scope")
local Cine = load("CinematicTiming")
local fs = require("@lune/fs")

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
eq(Tycoon.totalCost(Tycoon.pricing("O")), 8690, "O Level pays full price")
eq(Tycoon.totalCost(Tycoon.pricing("AS")), 8690, "AS pays full price")
-- v6: the website's profile.track decides the fast track's numbers
local siteFast = Tycoon.pricing("A", { name = "a_fast", costPercent = 40, gateDivisor = 3.5 })
local siteStd = Tycoon.pricing("O", { name = "standard", costPercent = 100, gateDivisor = 1 })
check(siteFast.fast and not siteStd.fast, "the website's track says who is on the fast track")
eq(Tycoon.totalCost(siteStd), 8690, "standard track from the website: full price")
local fast = Tycoon.totalCost(siteFast)
check(fast >= 3400 and fast <= 3600, "fast track is about 3,500 coins (got " .. fast .. ")")
eq(Tycoon.totalCost(Tycoon.pricing("A")), fast, "without a track the fallback (Config) gives the same fast price")
local cheaper = Tycoon.pricing("A", { name = "a_fast", costPercent = 30, gateDivisor = 5 })
check(Tycoon.totalCost(cheaper) < fast, "a lower cost_percent from the website lowers the prices (not hard-coded)")
eq(Tycoon.gateDays(#Catalog.Stages, cheaper), Catalog.Stages[#Catalog.Stages].weekGate * 7 / 5, "gate_divisor from the website shortens the gates")
eq(Tycoon.pricing("O", { costPercent = 250, gateDivisor = 0 }).costPercent, 100, "a bad cost_percent never raises prices")
for id, u in Catalog.ById do
	check(Tycoon.cost(id, siteFast) % Config.Tycoon.PriceStep == 0, id .. ": fast price is a multiple of 5")
	check(Tycoon.cost(id, siteFast) < u.cost, id .. ": fast price is lower")
	check(u.buildSeconds > 0 and u.buildSeconds <= 3 * 86400, id .. ": timer between 0 and 3 days")
	if u.cost >= 400 then
		check(u.buildSeconds >= 86400, id .. ": big upgrades take at least a day")
	end
end
local week0 = 0
for i, s in Catalog.Stages do
	check(s.weekGate >= week0, "stage gates go up: " .. s.id)
	week0 = s.weekGate
	eq(Tycoon.gateDays(i, siteFast), s.weekGate * 7 / 3.5, "fast gate is 3.5x shorter: " .. s.id)
end
eq(Catalog.Stages[1].weekGate, 0, "stage 1 is open from day one")

-- ---------------------------------------------------------------- tycoon rules
local student = { linked = true, tier = "O", daysEnrolled = 0, coins = 1000 }
local state = Tycoon.newState()
-- the free first build (server only, no website spend)
check(Tycoon.firstFree(state), "a new school's first build is free")
eq(Tycoon.priceFor(state, "notice_board", nil), 0, "the first build costs nothing")
check(Tycoon.canBuild(state, "notice_board", { linked = true, tier = "O", daysEnrolled = 0, coins = 0 }), "the free first build needs no coins")
check(not Tycoon.canBuild(state, "notice_board", { linked = false, tier = "O", daysEnrolled = 0, coins = 0 }), "still needs a linked account")
local used = Tycoon.newState()
used.freeUsed = true
check(not Tycoon.firstFree(used), "only once")
local hasOne = Tycoon.newState()
hasOne.built.front_path = 1
check(not Tycoon.firstFree(hasOne), "not for a school that already has a build")
local busy = Tycoon.newState()
table.insert(busy.building, { id = "front_path", startedAt = 0, finishAt = 10, duration = 10, cut = 0 })
check(not Tycoon.firstFree(busy), "not while the first build is still going")
check(Tycoon.merge(Tycoon.newState(), used).freeUsed == true, "the free build stays used after a save merge")
state.freeUsed = true -- the tests below are about paid builds
check(Tycoon.canBuild(state, "front_path", student), "can build the path on day one")
local ok, why = Tycoon.canBuild(state, "lamp_posts", student)
check(not ok and why == "Build Front Path first", "lamps need the path: " .. tostring(why))
ok, why = Tycoon.canBuild(state, "classroom_floor", student)
check(not ok and string.find(why, "Opens in 14 days") ~= nil, "classroom gated 2 weeks: " .. tostring(why))
ok, why = Tycoon.canBuild(state, "front_path", { linked = false, tier = "O", daysEnrolled = 0, coins = 1000 })
check(not ok and why == "Link your account first", "must be linked")
ok, why = Tycoon.canBuild(state, "notice_board", { linked = true, tier = "O", daysEnrolled = 0, coins = 50 })
check(not ok and why == "Needs 120 coins", "needs the coins: " .. tostring(why))
check(Tycoon.canBuild(state, "notice_board", { linked = true, tier = "A", daysEnrolled = 0, coins = 50, pricing = siteFast }), "fast track price 50 is enough")

-- stage 2 needs stage 1 finished even after the weeks have passed
local later = { linked = true, tier = "O", daysEnrolled = 30, coins = 5000 }
ok, why = Tycoon.canBuild(state, "classroom_floor", later)
check(not ok and why == "Finish Groundworks first", "stage 2 needs stage 1: " .. tostring(why))
for _, u in Catalog.Stages[1].upgrades do
	state.built[u.id] = 1
end
check(Tycoon.canBuild(state, "classroom_floor", later), "stage 2 opens after 2 weeks + stage 1")
-- fast track: 2 weeks / 3.5 = 4 days
check(not Tycoon.canBuild(state, "classroom_floor", { linked = true, tier = "A", daysEnrolled = 3.9, coins = 5000, pricing = siteFast }), "fast: not at 3.9 days")
check(Tycoon.canBuild(state, "classroom_floor", { linked = true, tier = "A", daysEnrolled = 4, coins = 5000, pricing = siteFast }), "fast: open at 4 days")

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

-- phase 8: the website's total cut
local b3 = { id = "z", startedAt = 100, finishAt = 100 + 86400, duration = 86400, cut = 0 }
eq(Tycoon.setCut(b3, 8640, 200), 8640, "one right answer: 10% off")
eq(b3.finishAt, 100 + 86400 - 8640, "finish = start + duration - cut")
eq(Tycoon.setCut(b3, 8640, 200), 0, "the same total again changes nothing (retry-safe)")
eq(Tycoon.setCut(b3, 4000, 200), 0, "never back down")
eq(Tycoon.setCut(b3, 99999, 200), 43200 - 8640, "never more than half")
eq(b3.cut, 43200, "cut stops at half")
local b4 = { id = "w", startedAt = 0, finishAt = 100, duration = 1000, cut = 0 }
eq(Tycoon.setCut(b4, 300, 150), 0, "an already finished build is left alone")

-- merge keeps built and the earliest build
local m = Tycoon.merge(
	{ built = { a = 5 }, building = { { id = "b", startedAt = 1, finishAt = 100, duration = 99, cut = 0 } } },
	{ built = { b = 9 }, building = { { id = "c", startedAt = 2, finishAt = 50, duration = 48, cut = 0 } } }
)
check(m.built.a == 5 and m.built.b == 9 and #m.building == 1 and m.building[1].id == "c", "merge: built beats building")

-- ---------------------------------------------------------------- mini-game rules (API v2)
local function entrant(id, tokens, daily, team)
	return { userId = id, linked = true, tokens = tokens, team = team, daily = daily or Mini.newDaily() }
end
local paid, reasons = Mini.decidePaid({ entrant(1, 20), entrant(2, 20) }, "1v1")
check(paid[1] and paid[2], "1v1: both paid")
paid, reasons = Mini.decidePaid({ entrant(1, 20), entrant(2, 4) }, "1v1")
check(paid[1] and not paid[2], "1v1: a player who can pay still pays when the other can't")
eq(reasons[2], "no_tokens", "reason for too few tokens")
check(Mini.reasonText("no_tokens") == "You need 5 tokens to enter", "reason text")
check(Mini.reasonText("something_new") ~= nil, "unknown reason codes still get a text")
local d3 = Mini.newDaily()
d3.vs["2"] = 3
paid, reasons = Mini.decidePaid({ entrant(1, 20, d3), entrant(2, 20) }, "1v1")
eq(reasons[1], "repeat_opponent", "no tokens after 3 games against the same opponent")
local dmix = Mini.newDaily()
dmix.vs["2"] = 3
paid = Mini.decidePaid({ entrant(1, 20, dmix), entrant(2, 20), entrant(3, 20) }, "ffa")
check(paid[1], "repeat limit only when it's every opponent in the game")
local d2 = Mini.newDaily()
d2.vs["2"] = 2
paid = Mini.decidePaid({ entrant(1, 20, d2), entrant(2, 20) }, "1v1")
check(paid[1] and paid[2], "the 3rd game still pays")
local capped = Mini.newDaily()
capped.won = 26
paid, reasons = Mini.decidePaid({ entrant(1, 20, capped), entrant(2, 20), entrant(3, 20) }, "ffa")
check(not paid[1] and reasons[1] == "daily_cap" and paid[2] and paid[3], "less than one entry left today: plays for fun")
local unlinked = entrant(4, 50)
unlinked.linked = false
paid, reasons = Mini.decidePaid({ unlinked, entrant(5, 50) }, "1v1")
check(not paid[4] and reasons[4] == "not_linked", "unlinked players never pay")
local dt = Mini.newDaily()
dt.vs["2"] = 5 -- played lots with teammate 2: fine
paid = Mini.decidePaid({ entrant(1, 20, dt, 1), entrant(2, 20, nil, 1), entrant(3, 20, nil, 2), entrant(4, 20, nil, 2) }, "team")
check(paid[1] and paid[2] and paid[3] and paid[4], "team: teammates don't count as opponents")

-- payouts (the website's examples)
local all = { [1] = true, [2] = true }
local prize, refund = Mini.payouts("1v1", { 1 }, all, {})
eq(prize[1], 10, "1v1 winner gets 10")
eq(prize[2], nil, "1v1 loser gets nothing")
prize, refund = Mini.payouts("1v1", {}, all, {})
check(refund[1] == 5 and refund[2] == 5 and next(prize) == nil, "draw: everyone's entry back")
local four = { [1] = true, [2] = true, [3] = true, [4] = true }
prize = Mini.payouts("team", { 1, 2 }, four, {})
check(prize[1] == 10 and prize[2] == 10 and prize[3] == nil, "2v2: each winner gets 10")
local three = { [1] = true, [2] = true, [3] = true }
prize = Mini.payouts("team", { 1 }, three, {})
eq(prize[1], 15, "1v2: the solo winner gets 15")
prize = Mini.payouts("team", { 2, 3 }, three, {})
check(prize[2] == 7 and prize[3] == 7, "1v2: the pair gets 7 each")
local six = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true }
prize = Mini.payouts("ffa", { 1 }, six, {})
eq(prize[1], 20, "ffa of 6: the winner gets 20 (the game cap, pot 30)")
local near = Mini.newDaily()
near.won = 27
prize = Mini.payouts("ffa", { 1 }, six, { [1] = near })
eq(prize[1], 5, "near the 30 a day: still at least the entry back")
local half = Mini.newDaily()
half.won = 22
prize = Mini.payouts("1v1", { 1 }, all, { [1] = half })
eq(prize[1], 8, "1v1 win cut to what's left of 30 a day")
prize = Mini.payouts("1v1", { 9 }, { [1] = true }, {})
check(next(prize) == nil, "an unpaid winner wins nothing")

-- winners from a ranking
local w = Mini.winners({ { 3 }, { 1 }, { 2 } }, nil)
check(#w == 1 and w[1] == 3, "ffa: the best player wins")
eq(#Mini.winners({ { 3, 1 }, { 2 } }, nil), 0, "ffa tie for first: a draw")
eq(#Mini.winners({ { 1, 2 } }, nil), 0, "one group: a draw")
w = Mini.winners({ { 2 }, { 1 } }, { [1] = 1, [2] = 2, [3] = 1, [4] = 2 })
check(#w == 2 and w[1] == 2 and w[2] == 4, "team: the whole team of the best player")
eq(#Mini.winners({ { 1, 2 }, { 3 } }, { [1] = 1, [2] = 2, [3] = 1 }), 0, "teams tied: a draw")

-- record
local rec = Mini.record(Mini.newDaily(), 10, { 2 })
check(rec.won == 10 and rec.vs["2"] == 1, "record keeps today's totals")
eq(Mini.roomLeft(rec, "ffa"), 20, "ffa: room for the full game cap")
rec.won = 25
eq(Mini.roomLeft(rec, "ffa"), 5, "30 a day caps the game cap")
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

-- ---------------------------------------------------------------- GUI themes
local c = Theme.parseHex("#FF8000")
check(c ~= nil and math.abs(c.R - 1) < 1e-6 and math.abs(c.G - 128 / 255) < 1e-6 and c.B == 0, "parse #RRGGBB")
check(Theme.parseHex("ff8000") ~= nil, "parse without #")
check(Theme.parseHex("#FF80") == nil and Theme.parseHex("red") == nil and Theme.parseHex(nil) == nil, "bad colours are ignored")
local site = { name = "Sunset", background = "#1A0F14", surface = "#2A1820", accent = "#FF8A3D", text = "#FFE9DC" }
local sp = Theme.fromSite(site)
check(sp ~= nil and sp.Sky == Theme.parseHex("#FF8A3D") and sp.Night == Theme.parseHex("#1A0F14"), "site theme maps accent and background")
check(Theme.fromSite({ accent = "#FF8A3D" }) == nil, "an incomplete site theme is ignored")
check(Theme.resolve("site", site).Sky == sp.Sky, "'site' follows the website")
check(Theme.resolve("site", nil).Night == Theme.Color.Night, "'site' without a website theme falls back to Midnight")
check(Theme.resolve("ocean", site).Sky == Theme.Presets.ocean.Sky, "a preset wins over the website")
check(Theme.resolve("nope", nil).Night == Theme.Color.Night, "unknown choice falls back to Midnight")
for _, name in Theme.PresetOrder do
	check(Theme.PresetNames[name] ~= nil, name .. ": has a display name")
	if name ~= "site" then
		for _, k in Theme.UiKeys do
			check(Theme.Presets[name][k] ~= nil, name .. "." .. k .. " set")
		end
	end
end

-- light and dark (follows the website's mode), and every theme choice has both
local bloxyLight = { name = "Bloxy", background = "#EFF7FF", surface = "#FFFFFF", accent = "#58CC02", text = "#1E293B" }
local bloxyDark = { name = "Bloxy (dark)", background = "#131F24", surface = "#202F36", accent = "#58CC02", text = "#F1F7FA" }
local gamer = { name = "Dark Gamer", background = "#090911", surface = "#11111F", accent = "#FF4655", text = "#E9EBFF" }
eq(Theme.siteMode(bloxyLight), "light", "Bloxy light is light mode")
eq(Theme.siteMode(bloxyDark), "dark", "Bloxy (dark) is dark mode")
eq(Theme.siteMode(gamer), "dark", "Dark Gamer is dark")
eq(Theme.siteMode(nil), "dark", "no website theme: the game's dark look")
eq(Theme.siteKey(bloxyDark), "bloxy", "website theme key: bloxy")
eq(Theme.siteKey(gamer), "gamer", "website theme key: gamer")
eq(Theme.siteKey({ name = "Retro (dark)" }), "retro", "website theme key: retro")
check(Theme.isLight(Theme.resolve("site", bloxyLight)) and not Theme.isLight(Theme.resolve("site", bloxyDark)), "'site' is light or dark like the website")
check(Theme.isLight(Theme.resolve("ocean", bloxyLight)) and not Theme.isLight(Theme.resolve("ocean", bloxyDark)), "game presets follow the website's light/dark mode")
check(not Theme.isLight(Theme.resolve("gamer", bloxyLight)), "Dark Gamer stays dark in light mode")
check(Theme.resolve("retro", bloxyLight).Night == Theme.parseHex("#D8D8D8"), "Retro light uses the website's Retro colours")
for _, name in Theme.PresetOrder do
	if name ~= "site" then
		for _, mode in { bloxyLight, bloxyDark } do
			local pal = Theme.resolve(name, mode)
			-- text must stand out from the panels in every theme and mode
			local function lum(c: any): number
				return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
			end
			check(math.abs(lum(pal.White) - lum(pal.Navy)) > 0.45, name .. " (" .. mode.name .. "): text contrasts with panels")
		end
	end
end
check(Theme.textTone("Gold", true) ~= Theme.Color.Gold and Theme.textTone("Gold", false) == Theme.Color.Gold, "gold text is darker only on light themes")

-- ---------------------------------------------------------------- sound (Config.Sounds, SoundKit)
eq(SoundKit.musicFor(0, false), "Day", "daytime plays the day music")
eq(SoundKit.musicFor(1, false), "Night", "night plays the softer night music")
eq(SoundKit.musicFor(0.3, false), "Day", "early dusk is still day music")
eq(SoundKit.musicFor(1, true), "MiniGame", "a match plays the mini-game music, day or night")
check(Config.Sounds.Music.Night.volume <= Config.Sounds.Music.Day.volume, "the night track is no louder than the day one")
local s1, v1 = SoundKit.hitTone(0.1)
local s2, v2 = SoundKit.hitTone(1)
check(s2 < s1 and v2 > v1, "a bigger hit sounds a little lower and louder")
check(s1 <= 1 and s2 >= 0.85, "hits keep a natural pitch (no harsh pitch tricks)")
eq(SoundKit.clickFor("site", "retro"), Config.Sounds.Click, "no theme click set: the one calm click")
Config.Sounds.ClickByTheme.retro = { id = "rbxassetid://1", volume = 0.2 }
eq(SoundKit.clickFor("site", "retro"), Config.Sounds.ClickByTheme.retro, "website theme Retro: its own click when one is set")
eq(SoundKit.clickFor("retro", nil), Config.Sounds.ClickByTheme.retro, "Retro chosen in game: its own click")
eq(SoundKit.clickFor("gamer", nil), Config.Sounds.Click, "other themes keep the calm click")
Config.Sounds.ClickByTheme.retro = nil
eq(#SoundKit.moneySounds(nil, { coins = 10, tokens = 5 }), 0, "joining isn't a gain")
eq(SoundKit.moneySounds({ coins = 10, tokens = 5 }, { coins = 30, tokens = 5 })[1], "Coins", "coins up: the coin sound")
eq(SoundKit.moneySounds({ coins = 10, tokens = 5 }, { coins = 10, tokens = 15 })[1], "Tokens", "tokens up: the token sound")
eq(#SoundKit.moneySounds({ coins = 30, tokens = 5 }, { coins = 10, tokens = 5 }), 0, "spending makes no coin sound")
for _, pet in Pets.List do
	check(Config.Sounds.Pets[pet.id] ~= nil, pet.id .. " has a sound entry")
end
-- every entry is silent (""), a confirmed Roblox built-in (rbxasset://sounds/...) or an uploaded id
local function validEntry(e: any): boolean
	return type(e) == "table" and type(e.id) == "string"
		and (e.id == "" or string.match(e.id, "^rbxasset://sounds/") ~= nil or string.match(e.id, "^rbxassetid://%d+$") ~= nil)
		and type(e.volume) == "number" and e.volume >= 0 and e.volume <= 0.6
end
local S0 = Config.Sounds
for group, list in { Music = S0.Music, Effects = S0.Effects, Pets = S0.Pets, Click = { Click = S0.Click, MenuOpen = S0.MenuOpen } } do
	for name, e in list do
		check(validEntry(e), "sound " .. group .. "." .. name .. " is a valid, calm entry")
	end
end
for _, name in { "Day", "Night", "MiniGame", "Intro" } do
	check(S0.Music[name] ~= nil, "music entry " .. name)
end
for _, name in { "Buy", "Coins", "Tokens", "Victory", "Defeat", "Hit", "Step", "PetStep" } do
	check(S0.Effects[name] ~= nil, "effect entry " .. name)
end
check(S0.Effects.Hit.volume <= 0.3, "hits are subtle")
-- battle, mini-game and building sounds: each has its own slot, all calm
local newSlots = { "Countdown", "Go", "Correct", "Wrong", "Knockout", "Shot", "Swing", "RoundWin", "RoundLose",
	"TileWarn", "TileDrop", "Orb", "GoldOrb", "GateOpen", "Finish", "Building", "BuildDone" }
for _, name in newSlots do
	check(S0.Effects[name] ~= nil and S0.Effects[name].volume <= 0.4, "effect entry " .. name .. " (calm)")
end
check(S0.Effects.Building.volume <= 0.15 and (S0.Effects.Building.range or 90) <= 80, "the construction loop is quiet and only heard close by")
check(S0.Effects.TileDrop.volume <= 0.2 and S0.Effects.TileWarn.volume <= 0.2, "tile sounds are soft (they repeat)")
for name, e in S0.Effects do
	if string.match(e.id, "^rbxasset://") then
		check(e.id == "rbxasset://sounds/action_jump.mp3" or e.id == "rbxasset://sounds/action_jump_land.mp3",
			"built-in " .. name .. " is one of the character sounds every client has")
	end
end
-- the candidate ids (README "Sound IDs to test"), the built-ins kept, the silent ones kept silent
local candidates = { Day = 9043887091, Night = 123133493743759, MiniGame = 9042113917 }
for name, id in candidates do
	eq(S0.Music[name].id, "rbxassetid://" .. id, "candidate music " .. name)
end
local fxCandidates = { Buy = 5245661723, Coins = 6787582810, Tokens = 330274138, Countdown = 137478153, Go = 76932672222714,
	Correct = 158050602, Wrong = 18435662576, Knockout = 127539968829015, Victory = 82897079787083, Defeat = 5188022160,
	RoundWin = 82897079787083, RoundLose = 5188022160, TileWarn = 158050602, TileDrop = 9126259915, Orb = 2848703459,
	GoldOrb = 76932672222714, GateOpen = 212719873, Finish = 82897079787083, BuildDone = 158050602 }
for name, id in fxCandidates do
	eq(S0.Effects[name].id, "rbxassetid://" .. id, "candidate effect " .. name)
end
eq(S0.Click.id, "rbxassetid://113397864512278", "candidate click")
eq(S0.MenuOpen.id, "rbxassetid://140910216", "candidate menu sound")
check(string.match(S0.Effects.Shot.id, "^rbxasset://") ~= nil and string.match(S0.Effects.Swing.id, "^rbxasset://") ~= nil
	and string.match(S0.Effects.Hit.id, "^rbxasset://") ~= nil, "Shot, Swing and Hit keep Roblox's built-in sounds")
check(S0.Effects.Building.id == "" and S0.Effects.Step.id == "" and S0.Effects.SprintStep.id == "" and S0.Effects.PetStep.id == "",
	"Building and the steps stay empty")
check(S0.PetsEnabled == false, "pet sounds are off")
-- which sound a match event makes on your screen
eq(SoundKit.matchSound("quizResult", { right = true }), "Correct", "a right answer")
eq(SoundKit.matchSound("quizResult", { right = false }), "Wrong", "a wrong answer")
eq(SoundKit.matchSound("out", {}), "Knockout", "you're out")
eq(SoundKit.matchSound("end", { players = 2, place = 1 }), "Victory", "won a match")
eq(SoundKit.matchSound("end", { players = 4, place = 3 }), "Defeat", "lost a match")
eq(SoundKit.matchSound("end", { players = 1, place = 1 }), nil, "alone: no victory fanfare")
eq(SoundKit.matchSound("sfx", { name = "Orb" }), "Orb", "a named effect")
eq(SoundKit.matchSound("sfx", { name = "NoSuchSound" }), nil, "an unknown name plays nothing")
eq(SoundKit.matchSound("status", { text = "3" }), nil, "other events are silent")
-- Duel Arena rounds
local r1 = SoundKit.duelRound({ { from = 1, to = 2, power = 1 } }, 1, 2)
check(r1[1] == "RoundWin" and r1[2] == "RoundLose", "struck without being struck: round won; the other lost it")
local r2 = SoundKit.duelRound({ { from = 1, to = 2, power = 1 }, { from = 2, to = 1, power = 0.5 } }, 1, 2)
check(r2[1] == nil and r2[2] == nil, "both struck: no round sound")
local r3 = SoundKit.duelRound({}, 1, 2)
check(r3[1] == nil and r3[2] == nil, "no strikes: no round sound")
check(S0.PetsEnabled == false or S0.PetEvery[1] >= 30, "pets are rare or off")
check(Config.Sounds.DefaultVolume.Music >= 0 and Config.Sounds.DefaultVolume.Effects <= 1, "default volumes 0..1")

-- ---------------------------------------------------------------- owner look (Owner.check)
check(Owner.check(1001, "tutor", 0, false), "the website's tutor account is the owner")
check(not Owner.check(1002, "student", 0, false), "a student is not the owner")
check(not Owner.check(1002, nil, 0, false), "an unlinked player is not the owner")
check(Owner.check(555, nil, 555, true), "the user the place is published on is the owner")
check(not Owner.check(555, nil, 555, false), "a group id that matches a UserId gives nothing")
check(not Owner.check(-1, "tutor", -1, true), "Studio test players are never the owner")
table.insert(Config.Owner.UserIds, 777)
check(Owner.check(777, nil, 0, false), "a UserId listed in Config.Owner is the owner")
table.remove(Config.Owner.UserIds)
check(not Owner.check(777, nil, 0, false), "and only while it is listed")

-- ---------------------------------------------------------------- 1v1 pad scopes (Scope)
eq(Scope.subjectOf("O Level Computer Science"), "computer-science", "course title to subject key")
eq(Scope.subjectOf("AS Level Economics"), "economics", "AS course to subject key")
eq(Scope.name("computer-science"), "Computer Science", "subject display name")
eq(Scope.name("further-maths"), "Further Maths", "unknown subjects are title-cased")
local own = { "computer-science", "business" }
check(Scope.isAll(Scope.normalize(nil, own)), "nothing chosen = all my subjects")
check(Scope.isAll(Scope.normalize({ economics = true }, own)), "a subject they don't take is dropped")
local cs = Scope.normalize({ ["computer-science"] = { 9, "2", "1", "5", "2", "bad chapter!" } }, own)
eq(table.concat(cs["computer-science"] :: any, ","), "1,2,5,9", "chapters cleaned, deduplicated, sorted")
local junk = Scope.normalize({ ["DROP TABLE"] = true, [1] = true, business = "yes" }, nil)
check(Scope.isAll(junk), "bad keys and values are ignored")
local all = Scope.expand({}, own)
check(all["computer-science"] == true and all.business == true, "all = every subject they take")
local o1 = Scope.overlap(Scope.expand({ ["computer-science"] = true, business = true }, own), { ["computer-science"] = true })
check(o1 ~= nil and o1["computer-science"] == true and o1.business == nil, "CS + Business meets CS: CS")
local o2 = Scope.overlap({ ["computer-science"] = { "1", "2", "5", "9" } }, { ["computer-science"] = { "2", "9", "12" } })
eq(o2 and table.concat(o2["computer-science"] :: any, ",") or "", "2,9", "chapters meet: the shared ones")
local o3 = Scope.overlap({ ["computer-science"] = true }, { ["computer-science"] = { "12" } })
eq(o3 and table.concat(o3["computer-science"] :: any, ",") or "", "12", "all CS meets CS ch 12: ch 12")
eq(Scope.overlap({ ["computer-science"] = { "1" } }, { ["computer-science"] = { "2" } }), nil, "no shared chapter: no match")
eq(Scope.overlap({ business = true }, { ["computer-science"] = true }), nil, "different subjects: no match")
check(Scope.overlap({}, { business = true }) ~= nil, "anything meets an unlinked player's all")
check(Scope.matches({ ["computer-science"] = { "12" } }, "O Level Computer Science", "12"), "CS ch 12 question fits CS ch 12")
check(not Scope.matches({ ["computer-science"] = { "12" } }, "O Level Computer Science", "11"), "CS ch 11 doesn't")
check(not Scope.matches({ ["computer-science"] = { "12" } }, "O Level Computer Science", nil), "no chapter number only fits a whole subject")
check(Scope.matches({ business = true }, "O Level Business", nil), "a whole subject takes any of its questions")
check(not Scope.matches({ business = true }, "O Level Computer Science", "1"), "other subjects don't fit")
eq(Scope.label({}), "All my subjects", "label: all")
eq(Scope.label({ business = true, ["computer-science"] = true }), "Business + Computer Science", "label: subjects")
eq(Scope.label({ ["computer-science"] = { "1", "2", "5", "9" } }), "Computer Science ch 1, 2, 5, 9", "label: chapters")
local api = Scope.toApi({ business = true, ["computer-science"] = { "12" } })
check(#api.subjects == 1 and api.subjects[1] == "business" and #api.chapters == 1 and api.chapters[1].number == "12", "scope for the website")
local qs = QuestionPick.fromBank({ { id = "a", prompt = "p", options = { "x", "y" }, correct = 0, course = "O Level Business", chapter = "Ops", number = 4 } })
check(qs[1].course == "O Level Business" and qs[1].number == "4", "bank questions keep their course and chapter number")

-- ---------------------------------------------------------------- first-join cinematic timing (CinematicTiming)
eq(Config.Sounds.Music.Intro.id, "rbxassetid://128100561912476", "the intro track is set")
local CC = Config.Cinematic
check(Cine.problem() == nil, "the cinematic's marks and camera keys are in order: " .. tostring(Cine.problem()))
check(CC.TrackSeconds == 112.86 and CC.End == 112.86, "the timeline is written for the 1:52.86 track")
check(CC.FadeIn == 3 and CC.TitleAt == 42 and CC.SubtitleAt == 43.5 and CC.TitlesOutAt == 62 and CC.StoryAt == 84
	and CC.BlackAt == 100 and CC.BarsOutAt == 106, "the marks match the agreed timeline")
-- the camera: a wide aerial high up, down over the buildings, onto the plaza by the title, no jumps on the way
local function camAt(t: number): (number, number)
	local x, y, z = Cine.camera(t)
	return math.sqrt(x * x + z * z), y
end
local r0, h0 = camAt(0)
local r24, h24 = camAt(24)
local r42, h42 = camAt(42)
check(h0 > 600 and r0 > 800, "it starts as a wide aerial")
check(h24 < h0 and r24 < r0 and r24 > 550, "by 24 s it is down over the buildings, outside the plot ring")
check(r42 < 120 and h42 < 50, "by the title it is at the plaza")
local px, py, pz = Cine.camera(0)
local jump = 0
for t = 0.1, CC.BarsOutAt, 0.1 do
	local x, y, z = Cine.camera(t)
	jump = math.max(jump, math.sqrt((x - px) ^ 2 + (y - py) ^ 2 + (z - pz) ^ 2))
	px, py, pz = x, y, z
end
check(jump < 15, "the camera never jumps more than 15 studs in a tenth of a second (" .. string.format("%.1f", jump) .. ")")
local x1, y1, z1 = Cine.camera(-5)
local x2, y2, z2 = Cine.camera(0)
check(x1 == x2 and y1 == y2 and z1 == z2, "before the first key it holds the first pose")
-- the fly-pasts: 12-31 s the player's plot, the arena row, the 1v1 pad; 68-81 s the book, kiosks, match pads
local function spot(x1: number, y1: number, z1: number, x2: number, y2: number, z2: number, size: number)
	return { from = { x = x1, y = y1, z = z1 }, to = { x = x2, y = y2, z = z2 }, size = size }
end
local function round(deg: number, r: number, y: number): (number, number, number)
	return math.sin(math.rad(deg)) * r, y, math.cos(math.rad(deg)) * r
end
local padX, _, padZ = round(Config.DuelPad.Angle, Config.DuelPad.Distance, 0)
local k1x, k1y, k1z = round(200, 24, 3)
local k2x, k2y, k2z = round(160, 24, 3)
local m1x, m1y, m1z = round(-25, 26, 1)
local m2x, m2y, m2z = round(25, 26, 1)
local allSpots = {
	plot = spot(0, 0, 550, 0, 0, 550, 300),
	arenas = spot(-4000, 400, 0, -2960, 400, 0, 92),
	pad = spot(padX, 0, padZ, padX, 0, padZ, 18),
	book = spot(0, 14, 0, 0, 14, 0, 14),
	kiosks = spot(k1x, k1y, k1z, k2x, k2y, k2z, 22),
	match = spot(m1x, m1y, m1z, m2x, m2y, m2z, 22),
}
local tours = Cine.tour(allSpots)
local g1, g2 = tours[1], tours[2]
check(#tours == 2 and #g1.stretches == 3 and #g2.stretches == 3, "two fly-pasts of three spots each")
check(g1.stretches[1].spot == allSpots.plot and g1.stretches[2].spot == allSpots.arenas and g1.stretches[3].spot == allSpots.pad, "first: plot, arenas, pad")
check(g2.stretches[1].spot == allSpots.book and g2.stretches[2].spot == allSpots.kiosks and g2.stretches[3].spot == allSpots.match, "then: book, kiosks, match pads")
check(g1.stretches[1].from == 12 and g1.outTo == 34 and g2.stretches[1].from == CC.TitlesOutAt + CC.TitlesOutSeconds and g2.outTo == CC.StoryAt,
	"the first runs 12 s to the swoop at 34 s, the second from the titles' end to the story line")
for gi, g in tours do
	for i = 1, #g.stretches - 1 do
		check(g.stretches[i].to == g.stretches[i + 1].from, "fly-past " .. gi .. " has no gaps (" .. i .. ")")
	end
end
local function lookAt(t: number, tr: any): (number, number, number)
	local _, _, _, lx, ly, lz = Cine.camera(t, tr)
	return lx, ly, lz
end
local lx, _, lz = lookAt(17, tours)
check(math.abs(lx) < 1 and math.abs(lz - 550) < 1, "after the glide down it looks at the player's plot")
local ax, ay = lookAt(22.5, tours)
check(ax > -4000 and ax < -2960 and ay > 390, "then it tracks along the arena row in the sky")
local qx, _, qz = lookAt(29, tours)
check(math.abs(qx - padX) < 1 and math.abs(qz - padZ) < 1, "then it looks at the 1v1 pad")
local cx, cy, cz = Cine.camera(29, tours)
check(math.sqrt((cx - padX) ^ 2 + (cz - padZ) ^ 2) < 80 and cy < 60, "close to the pad")
local bx0, by0, bz0 = lookAt(71, tours)
check(math.abs(bx0) < 1 and math.abs(by0 - 14.7) < 0.5 and math.abs(bz0) < 1, "after the titles it circles the book")
local kx0, _, kz0 = lookAt(74.75, tours)
check(kz0 < -20 and math.abs(kx0) < 2, "then past the kiosks")
local mx0, _, mz0 = lookAt(79, tours)
check(mz0 > 20 and math.abs(mx0) < 2, "then past the match pads")
for _, at in { 34, 84 } do
	local kx, ky, kz = Cine.camera(at)
	local tx, ty, tz = Cine.camera(at, tours)
	check(kx == tx and ky == ty and kz == tz, "at " .. at .. " s it is back on the planned path")
end
for _, at in { 12, 68 } do
	local fx, fy, fz = Cine.camera(at, tours)
	local gx, gy, gz = Cine.camera(at)
	check(math.abs(fx - gx) < 1e-6 and math.abs(fy - gy) < 1e-6 and math.abs(fz - gz) < 1e-6, "the fly-past at " .. at .. " s starts from the path, no jump")
end
-- under the titles and the story line the camera keeps moving (no still holds)
for _, span in { { 44, 62 }, { 62, 68 }, { 84, 100 } } do
	local x1, y1, z1 = Cine.camera(span[1], tours)
	local x2, y2, z2 = Cine.camera(span[2], tours)
	check(math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2 + (z2 - z1) ^ 2) > 30, "the camera moves over " .. span[1] .. "-" .. span[2] .. " s")
end
-- smooth everywhere except the cuts between spots, which are hidden by a dip to black
local bx, by, bz = Cine.camera(0, tours)
local badJump = 0
for t = 0.1, CC.BarsOutAt, 0.1 do
	local x, y, z = Cine.camera(t, tours)
	local j = math.sqrt((x - bx) ^ 2 + (y - by) ^ 2 + (z - bz) ^ 2)
	if j > 60 and Cine.dip(t, tours) < 0.75 and Cine.dip(t - 0.1, tours) < 0.75 then
		badJump = math.max(badJump, j)
	end
	bx, by, bz = x, y, z
end
eq(badJump, 0, "the fly-pasts only cut (a jump over 60 studs in 0.1 s) while the picture is dipped to black")
check(Cine.dip(g1.stretches[2].from, tours) == 1 and Cine.dip(g2.stretches[3].from, tours) == 1, "black at each cut")
check(Cine.dip(12, tours) == 0 and Cine.dip(23, tours) == 0 and Cine.dip(50, tours) == 0 and Cine.dip(68, tours) == 0, "no dip elsewhere")
-- a spot the server didn't send: its neighbours take its time; none at all: the Camera keys
local noArenas = Cine.tour({ plot = allSpots.plot, pad = allSpots.pad })
check(#noArenas == 1 and #noArenas[1].stretches == 2 and noArenas[1].stretches[1].to == 26.5, "no arenas: the plot holds until the pad")
local onlyPad = Cine.tour({ pad = allSpots.pad })
check(#onlyPad == 1 and onlyPad[1].stretches[1].from == 12 and onlyPad[1].stretches[1].glide == CC.Tours[1].stretches[1].glide, "only the pad: it takes the whole fly-past, gliding in")
check(#Cine.tour({}) == 0, "no spots: no fly-past")
local nx, ny, nz = Cine.camera(20, Cine.tour({}))
local ox, oy, oz = Cine.camera(20)
check(nx == ox and ny == oy and nz == oz, "no spots: the general descent runs")
eq(Cine.ramp(5, 0, 10), 0.5, "ramp halfway")
check(Cine.ramp(-1, 0, 10) == 0 and Cine.ramp(11, 0, 10) == 1, "ramp clamps")
-- the clock follows the track, survives the loop, falls back to the wall clock
local ck = Cine.clock(112.86)
eq(Cine.tick(ck, 0.1, 10), 10, "the clock follows the track position")
eq(Cine.tick(ck, 0.1, 9.9), 10, "and never runs backwards")
Cine.tick(ck, 0.1, 112.5)
check(math.abs(Cine.tick(ck, 0.1, 0.5) - 113.36) < 1e-6, "the looped track starting over keeps the clock counting")
local stall = Cine.tick(ck, 0.5, nil)
check(math.abs(stall - 113.86) < 1e-6, "a stalled track: the wall clock carries it")
local silent = Cine.clock(nil)
eq(Cine.tick(silent, 1, nil), CC.FallbackSpeed, "no track: the timeline runs FallbackSpeed fast")
check(not Cine.clock(0).fromTrack, "an unloaded track counts as none")
-- each tutorial card waits a beat before Next
eq(Cine.unlock("School"), 10, "Your school: 10 s")
eq(Cine.unlock("Build"), 8, "build faster: 8 s")
eq(Cine.unlock("Game"), 7, "each mini-game: 7 s")
eq(Cine.unlock("Pad"), 8, "1v1 pad: 8 s")
eq(Cine.unlock("Ready"), 5, "Ready: 5 s")
eq(Cine.unlock("Unknown"), 5, "an unknown card: 5 s")

-- ---------------------------------------------------------------- format
eq(Format.duration(93784), "1d 2h", "duration days")
eq(Format.duration(75), "1m 15s", "duration minutes")
eq(Format.number(8690), "8,690", "number with comma")
eq(Format.number(1234567), "1,234,567", "big number")
eq(Format.number(999), "999", "small number")

-- ---------------------------------------------------------------- book of knowledge messages
check(#Motivation.Messages >= 10, "at least 10 motivational messages")
for i, m in Motivation.Messages do
	check(type(m) == "string" and #m > 0 and #m <= 120, "message " .. i .. " is 1-120 characters")
	check(not string.find(string.lower(m), "http") and not string.find(m, "www%.") and not string.find(string.lower(m), "%.com"), "message " .. i .. " has no link")
end
check(Motivation.Cooldown >= 3, "book cooldown is at least 3 s")
do
	-- a fake Random that walks through every value: pick must never repeat the last message
	local seq = 0
	local fake = { NextInteger = function(_self: any, lo: number, hi: number): number
		seq += 1
		return lo + (seq % (hi - lo + 1))
	end }
	local last = Motivation.pick(nil, fake :: any)
	local repeats, outOfRange = 0, 0
	for _ = 1, 200 do
		local i = Motivation.pick(last, fake :: any)
		if i == last then
			repeats += 1
		end
		if i < 1 or i > #Motivation.Messages then
			outOfRange += 1
		end
		last = i
	end
	eq(repeats, 0, "book never shows the same message twice in a row")
	eq(outOfRange, 0, "book picks are in range")
end

-- ---------------------------------------------------------------- campus layout (300-stud plot)
do
	local half = Catalog.PlotSize / 2
	for id, u in Catalog.ById do
		local f = Catalog.BuildScale
		local hw, hd = u.size.w * f / 2, u.size.d * f / 2
		local r = math.max(hw, hd)
		check(math.abs(u.at.x) + r <= half and math.abs(u.at.z) + r <= half, id .. " fits inside the plot")
	end
	for i, slot in Catalog.DecorSlots do
		local clear = true
		for _, u in Catalog.ById do
			local f = Catalog.BuildScale
			if math.abs(slot.x - u.at.x) < u.size.w * f / 2 + slot.r and math.abs(slot.z - u.at.z) < u.size.d * f / 2 + slot.r then
				clear = false
			end
		end
		check(clear, "decoration slot " .. i .. " is clear of every building")
	end
end

-- ---------------------------------------------------------------- walk-in places (one interaction per building)
do
	for _, p in Places.List do
		local u = Catalog.ById[p.building]
		check(u ~= nil, p.id .. " is put up by a catalog upgrade")
		if u then
			local src = fs.readFile("src/server/Builders/Tycoon/" .. u.builder .. ".luau")
			check(string.find(src, 'Kit.place(m, "' .. p.id .. '"', 1, true) ~= nil, p.id .. " builder marks its interaction spot")
		end
		check(fs.isFile("src/server/Places/" .. p.id .. ".luau"), p.id .. " has its own handler module")
		check(#p.action > 0 and #p.action <= 24, p.id .. " prompt text is short")
	end
	check(Places.PromptDistance >= 6 and Places.Cooldown > 0, "place prompts have a reach and a cooldown")
end

-- ---------------------------------------------------------------- Phase 9: tracks, boards, votes, Quiz Battle
do
	-- tracks
	check(Tracks.isFastTrack("A") and not Tracks.isFastTrack("AS") and not Tracks.isFastTrack("O"), "only A Level is the fast track")
	check(not Tracks.ranked(true, "A"), "the fast track is hidden from the boards")
	check(Tracks.ranked(true, "O") and Tracks.ranked(true, "AS"), "O and AS Level are on the boards")
	check(not Tracks.ranked(false, "O"), "unlinked players are not on the boards")
	check(not Tracks.ranked(true, "O", false) and Tracks.ranked(true, "AS", true), "the website's on_leaderboards decides when it is sent")
	eq(#Tracks.reached("AS", 364), 0, "AS milestone not before 365 days")
	eq(#Tracks.reached("AS", 365), 1, "AS milestone at 365 days")
	eq(#Tracks.reached("O", 400), 0, "O Level has no time milestone")
	local due = 1800000000
	eq(#Tracks.reached("AS", 400, due, due - 1), 0, "as_year_at in the future: not yet, whatever the day count")
	eq(#Tracks.reached("AS", 10, due, due), 1, "as_year_at reached: the milestone is due")
	eq(Tracks.byId("as_one_year") and Tracks.byId("as_one_year").title, "as_year", "milestones are found by the website's key")
	eq(Tracks.byId("tycoon_complete"), Tracks.Complete, "tycoon_complete is the tycoon's milestone")
	eq(Titles.ById.as_year.name, "AS Graduate", "AS milestone title is AS Graduate")
	eq(Titles.ById.headmaster.text, "Academy Architect", "completion title is Academy Architect")
	check(string.find(Titles.ById.headmaster_trail.name, "Academy Architect", 1, true) ~= nil, "completion trail is named Academy Architect")
	for _, t in Tracks.List do
		for _, m in t.milestones do
			check(Titles.ById[m.title] ~= nil, "milestone " .. m.id .. " unlocks a real title")
		end
	end
	check(Titles.ById[Tracks.Complete.title] ~= nil and Titles.ById.headmaster_trail ~= nil, "completion unlocks the Academy Architect title and trail")
	-- weekly board: Monday 00:00 Mauritius time = Sunday 20:00 UTC
	local monday = 1797206400 - 4 * 3600 -- Monday 2026-12-14 00:00 Mauritius (Sunday 13 Dec 20:00 UTC)
	eq(Boards.weekKey(monday), Boards.weekKey(monday + 6 * 86400 + 86399), "one week, Monday to Sunday, one board")
	check(Boards.weekKey(monday - 1) ~= Boards.weekKey(monday), "the weekly board starts again on Monday, Mauritius time")
	eq(Boards.weekEndsIn(monday), 7 * 86400, "a week from Monday midnight to the next")
	eq(Boards.weekEndsIn(1797206400), 7 * 86400 - 4 * 3600, "Monday 00:00 UTC is already 4 hours into the Mauritius week")
	eq(IsoTime.parse("2026-12-20T20:00:00+00:00"), monday + 7 * 86400, "resets_at (Sunday 20:00 UTC) is next Monday in Mauritius")
	eq(Boards.rowText(1, "Student", 820, Format.number), "1.  Student   820 XP", "a board row: rank, Roblox name, XP")
	-- website dates
	eq(IsoTime.parse("1970-01-01T00:00:00Z"), 0, "ISO time: the epoch")
	eq(IsoTime.parse("2026-12-15T05:30:00.000Z"), 1797312600, "ISO time with milliseconds")
	eq(IsoTime.parse("2026-12-15T09:30:00+04:00"), 1797312600, "ISO time with an offset")
	eq(IsoTime.parse("2027-03-02"), IsoTime.parse("2027-03-01T20:00:00Z"), "a bare date is midnight Mauritius time")
	eq(IsoTime.parse("soon"), nil, "not a date")
	eq(IsoTime.parse(nil), nil, "no date")
	-- website names for the mini-games
	eq(GameCatalog.siteGame("duel"), "duel_arena", "Duel Arena answers are labelled duel_arena")
	for _, g in GameCatalog.List do
		local name = GameCatalog.siteGame(g.id)
		check(string.match(name, "^[a-z0-9_]+$") ~= nil and #name <= 30, g.id .. " has a valid website game name")
	end
	eq(GameCatalog.siteGame("quiz_battle"), "quiz_battle", "Quiz Battle keeps its name")
	eq(GameCatalog.siteGame("obby"), "obby", "the obby keeps its name")
	-- votes
	eq(VoteCatalog.monthKey(monday), "2026-12", "month key")
	eq(VoteCatalog.prevMonth("2027-01"), "2026-12", "previous month across the new year")
	eq(VoteCatalog.prevMonth("2026-12"), "2026-11", "previous month")
	for _, key in { "2026-12", "2027-01", "2027-02", "2027-03", "2027-04" } do
		local b = VoteCatalog.ballot(key)
		local seen, valid = {}, true
		for _, id in b do
			if seen[id] or not Titles.ById[id] then
				valid = false
			end
			seen[id] = true
		end
		check(#b == VoteCatalog.Choices and valid, key .. " ballot has " .. VoteCatalog.Choices .. " different real items")
	end
	check(table.concat(VoteCatalog.ballot("2026-12")) ~= table.concat(VoteCatalog.ballot("2027-01")), "ballots change month to month")
	local b = VoteCatalog.ballot("2026-12")
	eq(VoteCatalog.winner("2026-12", { [b[2]] = 3, [b[3]] = 1 }), b[2], "most votes wins")
	eq(VoteCatalog.winner("2026-12", { [b[3]] = 2, [b[1]] = 2 }), b[1], "a tie goes to the first listed")
	eq(VoteCatalog.winner("2026-12", {}), nil, "no votes, no winner")
	eq(VoteCatalog.winner("2026-12", { notOnBallot = 9 }), nil, "votes for other items don't count")
	-- Quiz Battle
	local r = QuizRules.rank({ { id = 1, outAt = 10, healthShare = 0 }, { id = 2, healthShare = 0.4 }, { id = 3, outAt = 20, healthShare = 0 } }, false)
	eq(r[1][1], 2, "standing beats knocked out")
	eq(r[2][1], 3, "out later beats out sooner")
	r = QuizRules.rank({ { id = 1, healthShare = 0.5 }, { id = 2, healthShare = 0.5 } }, false)
	eq(#r, 1, "same health at the bell is a draw")
	r = QuizRules.rank({ { id = 1, team = 1, healthShare = 0.2 }, { id = 2, team = 1, outAt = 5, healthShare = 0 }, { id = 3, team = 2, healthShare = 0.9 }, { id = 4, team = 2, healthShare = 0.9 } }, true)
	check(#r == 2 and table.find(r[1], 3) ~= nil and table.find(r[1], 4) ~= nil, "team with more standing wins")
	r = QuizRules.rank({ { id = 1, team = 1, healthShare = 0.5 }, { id = 2, team = 2, healthShare = 0.5 } }, true)
	eq(#r, 1, "equal teams draw")
	check(Config.Sprint.SprintSpeed > Config.Sprint.WalkSpeed, "sprinting is faster than walking")
end

-- ---------------------------------------------------------------- book pages and day/night
for i, d in Motivation.Doodles do
	check(#d > 0 and #d <= Motivation.NoteMax, "doodle " .. i .. " fits on a page")
end
check(Motivation.PageCount >= 1 and Motivation.PageCount <= 10, "book flips 1-10 pages before the message")
check(Config.DayNight.CycleMinutes >= 1, "day/night cycle is at least a minute")
eq(DayCycle.clockAt(0, 20), 6, "day starts at 06:00")
eq(DayCycle.clockAt(600, 20), 18, "half a 20-minute cycle later it's 18:00")
eq(DayCycle.clockAt(1200, 20), 6, "a full cycle wraps round")
eq(DayCycle.night(12), 0, "noon is day")
eq(DayCycle.night(0), 1, "midnight is night")
eq(DayCycle.night(18), 0.5, "18:00 is half way through dusk")
eq(DayCycle.night(6), 0.5, "06:00 is half way through dawn")
do
	local prev = DayCycle.night(17)
	local smooth = true
	for c = 17, 19, 0.1 do
		local n = DayCycle.night(c)
		if n < prev - 1e-9 or n - prev > 0.2 then
			smooth = false
		end
		prev = n
	end
	check(smooth, "dusk darkens smoothly")
end
eq(DayCycle.level(0, 0), 0, "lamps are off by day")
eq(DayCycle.level(1, 0), 1, "lamps are full at night")
eq(DayCycle.level(0, 0.45), 0.45, "the book's light still glows by day")


-- ---------------------------------------------------------------- round A: uneven teams, riding, questions
do
	local t21 = Mini.splitTeams({ 11, 22, 33 })
	local sizes = Mini.teamSizes(t21)
	eq(sizes[1] + sizes[2], 3, "3 players are all on a team")
	check(math.abs(sizes[1] - sizes[2]) == 1, "3 players split 2v1")
	local hc = Mini.handicap(t21)
	local solo = if sizes[1] == 1 then 1 else 2
	for id, team in t21 do
		eq(hc[id], if team == solo then 2 else 1, "2v1 handicap for " .. id)
	end
	local lives = Mini.extraLives(t21)
	local total = 0
	for id, n in lives do
		total += n
		eq(t21[id], solo, "only the solo player gets extra lives")
	end
	eq(total, 1, "2v1: one extra life")
	local t43 = Mini.splitTeams({ 1, 2, 3, 4, 5, 6, 7 })
	local l43 = Mini.extraLives(t43)
	local n43 = 0
	for _, n in l43 do
		n43 += n
	end
	eq(n43, 1, "4v3: one extra life for the three")
	local hc43 = Mini.handicap(t43)
	eq(hc43[2], 4 / 3, "4v3: the three get 4/3")
	eq(hc43[1], 1, "4v3: the four get 1")
	local even = Mini.handicap(Mini.splitTeams({ 1, 2, 3, 4 }))
	for _, v in even do
		eq(v, 1, "even teams: no handicap")
	end
	eq(next(Mini.extraLives(Mini.splitTeams({ 1, 2, 3, 4 }))), nil, "even teams: no extra lives")
	eq(next(Mini.handicap(nil)), nil, "no teams: no handicap")
	eq(Config.MiniGames.Modes.team.MinPlayers, 3, "Team mode starts with 3 (2v1)")
	-- Quiz Battle 2v1: the solo player still standing beats a team with one of two standing
	local r = QuizRules.rank({
		{ id = 1, healthShare = 0.2, team = 1 },
		{ id = 2, outAt = 5, healthShare = 0, team = 2 },
		{ id = 3, healthShare = 1, team = 2 },
	}, true)
	eq(r[1][1], 1, "2v1: the solo survivor's team wins")
	local r2 = QuizRules.rank({
		{ id = 1, outAt = 4, healthShare = 0, team = 1 },
		{ id = 2, healthShare = 0.5, team = 2 },
		{ id = 3, healthShare = 0.5, team = 2 },
	}, true)
	eq(#r2[1], 2, "2v1: the pair wins when the solo player is out")
	-- moving about
	eq(Config.moveSpeed(false, false), 16, "walk 16")
	eq(Config.moveSpeed(false, true), 28, "sprint 28")
	check(Config.moveSpeed(true, false) > Config.moveSpeed(false, true), "riding beats sprinting")
	check(Config.moveSpeed(true, true) > Config.moveSpeed(true, false), "sprinting on a pet adds more")
	-- picking questions
	local good = { id = "a", prompt = "?", options = { "x", "y" }, correct = 1, fromSite = true }
	local bad = { id = "b", prompt = "?", options = { "x", "y" }, correct = 2, fromSite = true }
	local dup = { id = "a", prompt = "again", options = { "x", "y" }, correct = 0, fromSite = false }
	local gen = { id = "g", prompt = "?", options = { "x", "y", "z" }, correct = 0, fromSite = false }
	local picked = QuestionPick.pick({ { good, bad }, { dup, gen } }, 3)
	eq(#picked, 2, "bad and repeated questions are skipped")
	eq(picked[1].id, "a", "own questions come first")
	eq(picked[2].id, "g", "then general ones")
	eq(#QuestionPick.pick({ {}, { gen, good } }, 1), 1, "stops at the count")
	local bank = QuestionPick.fromBank({ { id = "q1", prompt = "p", options = { "1", "2" }, correct = "1", chapter = "Ch 1" }, { id = "q2", prompt = "p", options = { "1" }, correct = 0 } })
	eq(#bank, 1, "the bank's answer keeps usable questions")
	eq(bank[1].correct, 1, "string answers become numbers")
	eq(bank[1].topic, "Ch 1", "chapter is the topic")
	eq(#QuestionPick.fromBank({ linked = false }), 0, "a not-linked answer gives no questions")
	local fallback = require("../src/server/MiniGames/QuizFallback")
	for _, q in fallback do
		check(QuestionPick.usable({ id = q.id, prompt = q.prompt, options = q.options, correct = q.correct }), "general question usable: " .. q.id)
	end
end


-- ---------------------------------------------------------------- round B: question round, gear tiers, choosing
do
	-- one question: fastest right = 3, other right = 2, wrong = 1
	local t1 = Mini.tiers({ { id = 1, right = 1, ms = 4000 }, { id = 2, right = 1, ms = 2500 }, { id = 3, right = 0, ms = 900 } }, 1)
	eq(t1[2], 3, "fastest right answer: overpowered gear")
	eq(t1[1], 2, "right but slower: better gear")
	eq(t1[3], 1, "wrong (even if fast): normal gear")
	local none = Mini.tiers({ { id = 1, right = 0, ms = 12000 }, { id = 2, right = 0, ms = 3000 } }, 1)
	eq(none[1], 1, "nobody right: all normal (1)")
	eq(none[2], 1, "nobody right: all normal (2)")
	-- three questions: more than half right counts; the most right beats the fastest
	local t3 = Mini.tiers({ { id = 1, right = 3, ms = 20000 }, { id = 2, right = 2, ms = 9000 }, { id = 3, right = 1, ms = 3000 } }, 3)
	eq(t3[1], 3, "3 questions: most right gets the top gear")
	eq(t3[2], 2, "3 questions: 2 right is better gear")
	eq(t3[3], 1, "3 questions: 1 right is normal gear")
	local threes = 0
	for _, tier in Mini.tiers({ { id = 1, right = 1, ms = 1000 }, { id = 2, right = 1, ms = 1000 } }, 1) do
		if tier == 3 then
			threes += 1
		end
	end
	eq(threes, 1, "only one player gets the top gear, even on a tie")
	-- every game has three tiers, tier 1 is the plain one, tiers get better
	for _, g in GameCatalog.List do
		local edges = Config.Edges[g.edges]
		check(edges ~= nil and #edges == 3, g.id .. ": three gear tiers")
		eq(#g.edgeText, 3, g.id .. ": three tier texts")
		check(g.questions >= 2, g.id .. ": asks more than one question before the gear")
		eq(GameCatalog.key(g.id, "1v1"), g.id .. "/1v1", g.id .. ": queue key")
		local gid, mode = GameCatalog.parse(GameCatalog.key(g.id, "team"))
		eq(gid, g.id, g.id .. ": key parses back")
		eq(mode, "team", g.id .. ": mode parses back")
	end
	local f = Config.Edges.fight
	check(f[1].Damage == 1 and f[2].Damage > 1 and f[3].Damage > f[2].Damage, "fight gear: hits grow by tier")
	check(f[3].Health > f[2].Health and f[2].Health > f[1].Health, "fight gear: health grows by tier")
	local ft = Config.Edges.falling_tiles
	check(ft[1].Speed == 16 and ft[1].Lives == 0, "Falling Tiles tier 1 is normal")
	check(ft[3].Lives >= 1 and ft[3].Speed > ft[2].Speed, "Falling Tiles tier 3 is the strongest")
	local orb = Config.Edges.orb_rush
	check(orb[1].Magnet == 0 and orb[1].Points == 1, "Orb Rush tier 1 is normal")
	check(orb[3].Magnet > orb[2].Magnet and orb[2].Magnet > 0, "Orb Rush magnets grow by tier")
	for _, list in Config.Edges do
		for _, e in list do
			if e.Speed then
				check(e.Speed ~= Config.Sprint.SprintSpeed and e.Speed ~= Config.Ride.Speed and e.Speed ~= Config.Ride.SprintSpeed, "gear speeds aren't sprint/ride speeds (the movement script leaves them alone)")
			end
		end
	end
	check(GameCatalog.valid("orb_rush", "ffa"), "valid game and mode")
	check(not GameCatalog.valid("orb_rush", "2v2"), "unknown mode refused")
	check(not GameCatalog.valid("nope", "1v1"), "unknown game refused")
	check(not GameCatalog.valid(5, {}), "junk refused")
end


-- ---------------------------------------------------------------- round C: Obby of Knowledge, Duel Arena
do
	eq(#GameCatalog.List, 6, "six games to choose from")
	eq(GameCatalog.ById.duel.modes.team, nil, "Duel Arena has no team mode")
	check(GameCatalog.ById.duel.modes["1v1"] == true, "Duel Arena is 1v1")
	check(GameCatalog.valid("obby", "ffa"), "Obby has free-for-all")
	-- obby: finished first > finished later > more gates > got there sooner
	local r = Mini.raceRank({
		{ id = 1, reached = 4, finishedAt = 90, lastAt = 80 },
		{ id = 2, reached = 4, finishedAt = 70, lastAt = 60 },
		{ id = 3, reached = 3, lastAt = 50 },
		{ id = 4, reached = 3, lastAt = 40 },
		{ id = 5, reached = 1, lastAt = 10 },
	}, false)
	eq(r[1][1], 2, "first to finish wins")
	eq(r[2][1], 1, "then the next finisher")
	eq(r[3][1], 4, "same gates: who got there sooner")
	eq(r[4][1], 3, "then the later one")
	eq(r[5][1], 5, "fewest gates last")
	eq(#Mini.raceRank({ { id = 1, reached = 2, lastAt = 30 }, { id = 2, reached = 2, lastAt = 30 } }, false), 1, "exact tie is a draw")
	-- teams: average progress, so 2v1 is fair
	local rt = Mini.raceRank({
		{ id = 1, reached = 4, finishedAt = 100, lastAt = 90, team = 1 },
		{ id = 2, reached = 2, lastAt = 40, team = 2 },
		{ id = 3, reached = 4, finishedAt = 95, lastAt = 85, team = 2 },
	}, true)
	eq(rt[1][1], 1, "solo finisher beats a pair with one finisher (average progress)")
	local tie = Mini.raceRank({
		{ id = 1, reached = 4, finishedAt = 100, lastAt = 90, team = 1 },
		{ id = 2, reached = 4, finishedAt = 80, lastAt = 70, team = 2 },
	}, true)
	eq(tie[1][1], 2, "equal progress: the team with the first finisher")
	-- duel strikes
	local s = Mini.duelStrikes({ id = 1, right = true, ms = 4000 }, { id = 2, right = true, ms = 2000 }, 0.5)
	eq(#s, 2, "both right: two strikes")
	eq(s[1].from, 2, "the faster right answer strikes first")
	eq(s[1].power, 1, "first strike is full")
	eq(s[2].power, 0.5, "the slower right answer strikes for half")
	eq(s[2].to, 2, "and hits the other player")
	local s1 = Mini.duelStrikes({ id = 1, right = false, ms = 500 }, { id = 2, right = true, ms = 9000 }, 0.5)
	eq(#s1, 1, "one right: one strike")
	eq(s1[1].to, 1, "the wrong one gets hit")
	eq(#Mini.duelStrikes({ id = 1, right = false, ms = 1 }, { id = 2, right = false, ms = 1 }, 0.5), 0, "both wrong: no strikes")
	check(Config.Duel.Rounds >= 3 and Config.Duel.SlowStrike < 1, "duel numbers")
	check(Config.Obby.Gates >= 1 and Config.Obby.Seconds > 0, "obby numbers")
	local ob = Config.Edges.obby
	check(ob[1].Passes == 0 and ob[3].Passes >= 1, "only the top obby tier has a Hall Pass")
end

-- ---------------------------------------------------------------- round 8: push glove, mistakes, tutor events
do
	local PushRules = load("PushRules")
	local P = Config.Push
	local g = Config.Edges.push
	check(g[1].Power == 1 and g[2].Power > g[1].Power and g[3].Power > g[2].Power, "push gloves get stronger by tier")
	check(g[3].Cooldown <= g[2].Cooldown and g[2].Cooldown <= g[1].Cooldown, "better gloves push more often")
	eq(PushRules.glove(nil).Name, g[1].Name, "no tier: the normal glove")
	eq(PushRules.glove(9).Name, g[3].Name, "tiers are clamped")
	local s1 = PushRules.speed(g[1].Power, 0)
	local s3 = PushRules.speed(g[3].Power, 0)
	check(s3 > s1, "a fast right answer pushes harder than a wrong one")
	local side, up = PushRules.speed(1000, 0)
	check(math.sqrt(side * side + up * up) <= P.MaxSpeed + 1e-6, "no push goes over MaxSpeed")
	local c1 = PushRules.speed(g[3].Power, 1)
	check(c1 < s3 and math.abs(c1 - math.min(s3 * P.ChainShare, P.MaxSpeed)) < 1e-6 or c1 < s3, "a chain bump is weaker")
	check(PushRules.chains(0, 40) and not PushRules.chains(P.ChainDepth, 40), "chains stop at ChainDepth")
	check(not PushRules.chains(0, P.ChainMinSpeed - 1), "a slow player bumps nobody")
	check(PushRules.ready(10, nil, 1) and not PushRules.ready(10, 9.5, 1) and PushRules.ready(10, 9, 1), "push cooldown")
	check(not PushRules.open(10, 10 - P.Immune / 2) and PushRules.open(10, 10 - P.Immune), "pushed players are briefly immune")
	check(PushRules.floats(0, 0, 100, nil), "a low roll floats")
	check(not PushRules.floats(0.99, 0, 100, nil), "a high roll doesn't")
	check(not PushRules.floats(0, 1, 100, nil), "chain bumps never float")
	check(not PushRules.floats(0, 0, 100, 100 - P.FloatCooldown / 2), "no second float within FloatCooldown")
	check(P.FloatSeconds <= 2 and P.Seconds <= 0.5 and P.ChainDepth <= 3, "the caps stay small")
	local me = { x = 0, z = 0, lx = 0, lz = -1 }
	eq(PushRules.pick(me, { { id = 1, x = 0, z = -5 }, { id = 2, x = 0, z = -3 } }, 7), 2, "pushes the nearest in front")
	eq(PushRules.pick(me, { { id = 1, x = 0, z = 5 } }, 7), nil, "nobody behind you")
	eq(PushRules.pick(me, { { id = 1, x = 0, z = -9 } }, 7), nil, "nobody out of reach")
	eq(PushRules.pick(me, { { id = 1, x = 0.5, z = 0.5 } }, 7), 1, "right on top of you counts")
	local dx, dz = PushRules.direction(0, 0, 3, 4, 0, 1)
	check(math.abs(dx - 0.6) < 1e-6 and math.abs(dz - 0.8) < 1e-6, "pushed away from the pusher")
	local fx, fz = PushRules.direction(1, 1, 1, 1, 0, -2)
	check(fx == 0 and fz == -1, "same spot: the way the pusher faces")
	local vx, vy, vz = PushRules.clamp(300, 0, 400)
	check(math.abs(math.sqrt(vx * vx + vy * vy + vz * vz) - P.MaxSpeed) < 1e-6, "clamp cuts to MaxSpeed")
	-- Push Off
	local push = GameCatalog.ById.push_off
	check(push ~= nil and push.edges == "push" and push.modes["1v1"] and push.modes.team and push.modes.ffa, "Push Off: all modes, push gear")
	eq(GameCatalog.siteGame("push_off"), "push_off", "Push Off's name on the website")
	check(string.match(GameCatalog.siteGame("push_off"), "^[a-z0-9_]+$") ~= nil and #GameCatalog.siteGame("push_off") <= 30, "a name the website takes")
	local rings = Config.PushOff.Rings
	for i = 2, #rings do
		check(rings[i] < rings[i - 1], "Push Off rings get smaller inwards")
	end
	check(Config.PushOff.ShrinkFrom + (#rings - 2) * Config.PushOff.ShrinkEvery < Config.PushOff.Seconds, "every ring can drop before the time runs out")
	check(Config.Duel.RingOut > 0 and Config.Duel.RingOut < 0.5, "a ring-out costs some duel health, not all")

end
do
	local MistakeRules = load("MistakeRules")
	-- mistakes come back
	local function q(id: string): any
		return { id = id, prompt = "p" .. id, options = { "a", "b", "c" }, correct = 1, fromSite = true }
	end
	local DAY = 86400
	local back = Config.Mistakes.ReturnAfterDays * DAY
	local list = MistakeRules.wrong({}, q("1"), 1000)
	eq(#list, 1, "a wrong answer is saved")
	eq(list[1].dueAt, 1000 + back, "it comes back ReturnAfterDays later")
	eq(#MistakeRules.due(list, 1000 + back - 1, 5), 0, "not before")
	eq(#MistakeRules.due(list, 1000 + back, 5), 1, "then it's due")
	local again = MistakeRules.wrong(list, q("1"), 5000)
	eq(#again, 1, "wrong again: still one entry")
	eq(again[1].misses, 2, "missed twice")
	eq(again[1].dueAt, 5000 + back, "wrong again: comes back later again")
	local cleared, was = MistakeRules.right(again, "1")
	check(was and #cleared == 0, "right: off the list")
	local _, notOn = MistakeRules.right(again, "nope")
	check(not notOn, "right on another question: nothing to clear")
	local many = {}
	for i = 1, Config.Mistakes.Keep + 5 do
		many = MistakeRules.wrong(many, q(tostring(i)), i)
	end
	eq(#many, Config.Mistakes.Keep, "kept short")
	local oldest = math.huge
	for _, e in many do
		oldest = math.min(oldest, e.wrongAt)
	end
	eq(oldest, 6, "the oldest mistakes go first")
	local due = MistakeRules.due({
		{ q = q("a"), wrongAt = 0, dueAt = 300, misses = 1 },
		{ q = q("b"), wrongAt = 0, dueAt = 100, misses = 1 },
		{ q = q("c"), wrongAt = 0, dueAt = 200, misses = 1 },
	}, 1000, 2)
	eq(#due, 2, "at most max")
	eq(due[1].id, "b", "the longest waiting first")
	local kept = MistakeRules.due({ { q = q("a"), wrongAt = 0, dueAt = 0, misses = 1 } }, 1, 5, function(x)
		return x.id ~= "a"
	end)
	eq(#kept, 0, "outside the scope: left for later")
	eq(MistakeRules.room(1), 1, "a one-question round can be a mistake")
	eq(MistakeRules.room(3), math.min(2, Config.Mistakes.PerRound), "three questions: at most two back")
	eq(MistakeRules.room(7), Config.Mistakes.PerRound, "never more than PerRound")
	eq(#MistakeRules.clean("junk"), 0, "junk in the DataStore: nothing")
	eq(#MistakeRules.clean({ { q = q("x"), wrongAt = 1, dueAt = 2 }, { q = { id = "" }, wrongAt = 1, dueAt = 2 }, 5 }), 1, "broken entries dropped")
	local long = q("z")
	long.prompt = string.rep("x", 5000)
	check(#MistakeRules.slim(long).prompt <= 600, "saved questions are trimmed")

end
do
	local EventRules = load("EventRules")
	-- tutor events
	local off = EventRules.parse(nil)
	check(off.doubleXp == false and off.liveQuizAt == nil, "missing events: all off")
	check(EventRules.parse("junk").doubleXp == false, "junk events: off")
	check(EventRules.parse({ double_xp = "yes" }).doubleXp == false, "only true switches double XP on")
	local on = EventRules.parse({ double_xp = true, live_quiz_at = "2026-12-20T16:00:00Z" })
	check(on.doubleXp, "double XP on")
	eq(on.liveQuizAt, IsoTime.parse("2026-12-20T16:00:00Z"), "the live quiz time is read")
	eq(EventRules.parse({ live_quiz_at = 0 }).liveQuizAt, nil, "no time: no quiz")
	eq(EventRules.parse({ live_quiz_at = "soon" }).liveQuizAt, nil, "a broken time: no quiz")
	eq(EventRules.phase(100, nil), "none", "no quiz set")
	eq(EventRules.phase(99, 100), "soon", "before the start")
	eq(EventRules.phase(100, 100), "now", "at the start")
	eq(EventRules.phase(100 + Config.Events.LiveQuiz.LateSeconds + 1, 100), "over", "too late: not run")
	check(EventRules.phase(100 + Config.Events.LiveQuiz.LateSeconds, 100) == "now", "a quiz stays runnable for its 10 minutes")
	check(EventRules.xpShown == nil, "the game has no XP doubling of its own (the website doubles)")
	check(Config.Events.PollSeconds >= 15 and Config.Events.PollSeconds <= 30, "events are polled every 15-30 seconds")
	eq(Config.Events.LiveQuiz.LateSeconds, 600, "live_quiz_at stays set 10 minutes")
	local ranked = EventRules.rank({ { id = 1, right = 3, ms = 9000 }, { id = 2, right = 4, ms = 20000 }, { id = 3, right = 3, ms = 5000 } })
	check(ranked[1].id == 2 and ranked[2].id == 3 and ranked[3].id == 1, "live quiz: most right, then fastest")
	eq(EventRules.clock(65), "1:05", "countdown clock")
	eq(EventRules.clock(3725), "1:02:05", "countdown clock with hours")

	-- the new sound slots exist and are silent until picked
	for _, name in { "Push", "PushHit", "PushChain", "PushFloat", "RingDrop", "RingOut", "MistakeBack", "LiveQuiz", "DoubleXp" } do
		local e = Config.Sounds.Effects[name]
		check(e ~= nil and e.id == "" and e.volume <= 0.4, name .. ": an empty, calm slot")
	end
	eq(SoundKit.matchSound("quiz", { again = true }), "MistakeBack", "a returning mistake has its sound")
	eq(SoundKit.matchSound("quiz", {}), nil, "a normal question doesn't")
	check(Config.DayNight.Stars > 0 and #Config.DayNight.AuroraColors >= 2, "a night sky with stars and an aurora")
end

-- ---------------------------------------------------------------- the study apartment
do
	local HomeCatalog = load("HomeCatalog")
	local HomeRules = load("HomeRules")
	local StudyRules = load("StudyRules")
	local IsoTime = load("IsoTime")

	-- the catalog: the flat and a study desk are free for everyone (nobody locked out); prices are sensible
	check(HomeCatalog.ById.flat and HomeCatalog.ById.flat.starter and HomeCatalog.ById.flat.cost == 0, "the flat is free from the start")
	check(HomeCatalog.ById.desk and HomeCatalog.ById.desk.starter and HomeCatalog.ById.desk.study, "a free study desk opens the study screen")
	local studySpots, builders = 0, {}
	for _, item in HomeCatalog.List do
		check(item.cost >= 0 and item.cost <= 5000, item.id .. ": a price the website can charge")
		check((item.cost == 0) == (item.starter == true), item.id .. ": free exactly when it's a starter")
		check(type(item.builder) == "string" and not builders[item.builder], item.id .. ": its own builder")
		builders[item.builder] = true
		check(math.abs(item.at.x) <= HomeCatalog.Inside.w / 2 and math.abs(item.at.z) <= HomeCatalog.Inside.d / 2, item.id .. ": inside the flat")
		check(#("home:" .. item.id) <= 60, item.id .. ": a valid spend item name")
		if item.study then
			studySpots += 1
		end
	end
	check(studySpots >= 2, "a desk and a PC to study at")
	check(HomeCatalog.totalCost() > 0 and HomeCatalog.totalCost() < Catalog.totalCost() / 5, "the furniture costs far less than the school")
	-- the lot sits outside the plot (beyond its front curb) and clear of the hub road
	local L = HomeCatalog.Lot
	check(L.z + L.d / 2 < -Catalog.PlotSize / 2, "the flat is outside the school's plot")
	check(L.x + L.w / 2 < -7, "the flat is clear of the hub road")
	eq(L.x + HomeCatalog.RoadEdge, -7, "the garden path ends at the road's edge")

	-- prices and buying
	eq(HomeRules.cost("bed"), HomeCatalog.ById.bed.cost, "normal price")
	eq(HomeRules.cost("bed", { costPercent = 40 }), 50, "the A Level fast track pays 40% (rounded to 5)")
	eq(HomeRules.cost("desk", { costPercent = 40 }), 0, "free stays free")
	eq(HomeRules.prices().pc, HomeCatalog.ById.pc.cost, "the menu's prices")
	local owned = {}
	check(HomeRules.owns(owned, "flat") and HomeRules.owns(owned, "desk"), "everyone owns the starters")
	check(not HomeRules.owns(owned, "bed"), "furniture is bought")
	local ok, why = HomeRules.canBuy(owned, "bed", true, 500)
	check(ok and why == nil, "enough coins: can buy")
	ok, why = HomeRules.canBuy(owned, "bed", true, 10)
	check(not ok and string.find(why or "", "120", 1, true) ~= nil, "not enough coins: says the price")
	ok = HomeRules.canBuy(owned, "bed", false, 500)
	check(not ok, "not linked: can't spend coins")
	ok = HomeRules.canBuy(owned, "desk", true, 500)
	check(not ok, "a starter can't be bought")
	ok = HomeRules.canBuy({ bed = 1 }, "bed", true, 500)
	check(not ok, "bought once only")
	ok = HomeRules.canBuy(owned, "throne", true, 500)
	check(not ok, "unknown items are refused")
	ok = HomeRules.canBuy(owned, 42, true, 500)
	check(not ok, "a client's junk is refused")
	local clean = HomeRules.sanitize({ owned = { bed = 5, flat = 1, throne = 2, rug = "x" } })
	check(clean.bed == 5 and clean.flat == nil and clean.throne == nil and clean.rug == nil, "saved furniture is cleaned")
	eq(next(HomeRules.sanitize(nil)), nil, "nothing saved: nothing owned")
	eq(HomeRules.requestId(42, "bed"), "home-42-bed", "one request id per item: charged once ever")

	-- the study screen's subjects and notes
	local subs = StudyRules.subjects({ "computer-science", "business", "business" })
	check(#subs == 2 and subs[1].name == "Computer Science", "the student's own subjects, named, no repeats")
	eq(#StudyRules.subjects(nil), #StudyRules.AllSubjects, "no subjects chosen: all of them")
	local keys = { "computer-science", "business" }
	eq(StudyRules.noteSubject("Computer Science", keys), "computer-science", "a note's topic names its subject")
	eq(StudyRules.noteSubject("O Level Business", keys), "business", "a course name too")
	eq(StudyRules.noteSubject("computer science", keys), "computer-science", "any case")
	eq(StudyRules.noteSubject("Algebra", keys), nil, "a topic of its own: Other")
	eq(StudyRules.noteSubject(nil, keys), nil, "no topic: Other")
	eq(StudyRules.noteSubject("Algebra", keys, "business"), "business", "the website's subject wins (v8)")
	eq(StudyRules.noteSubject("Algebra", keys, "biology"), nil, "a subject they don't take: Other")

	-- homework from the website
	local hw = StudyRules.parseHomework({ homework = {
		{ id = "a", title = "Later", due_at = "2026-12-30T10:00:00Z", course = "O Level Business", xp = 80 },
		{ id = "b", title = "No date", kind = "worksheet", subject = "computer-science" },
		{ id = "c", title = "Soon", due_at = "2026-12-23T10:00:00Z", subject = "business", xp = 40.7 },
		{ title = "no id" }, "junk",
	} })
	eq(#hw, 3, "bad rows are skipped")
	check(hw[1].id == "c" and hw[2].id == "a" and hw[3].id == "b", "soonest first, no deadline last")
	eq(hw[2].subject, "business", "the subject from the course when not given")
	eq(hw[3].kind, "worksheet", "kind kept")
	eq(hw[1].xp, 40, "whole XP")
	eq(hw[3].dueAt, nil, "no deadline")
	eq(#StudyRules.parseHomework(nil), 0, "no answer: no homework")
	eq(StudyRules.parseHomework({ homework = { { id = "x", title = "T", due_at = "2026-12-21T06:49:11.938729+00:00" } } })[1].dueAt,
		IsoTime.parse("2026-12-21T06:49:11Z"), "the website's date format (fractions, +00:00)")
	local many = {}
	for i = 1, 30 do
		table.insert(many, { id = "h" .. i, title = "Task " .. i })
	end
	eq(#StudyRules.parseHomework({ homework = many }), StudyRules.MaxHomework, "at most 20")
	local now = IsoTime.parse("2026-12-22T10:00:00Z") :: number
	local text, tone = StudyRules.dueText(nil, now)
	check(text == "No deadline" and tone == "good", "no deadline")
	text, tone = StudyRules.dueText(now + 5 * 3600, now)
	check(text == "Due in 5 hours" and tone == "warn", "due today")
	text, tone = StudyRules.dueText(now + 2 * 86400, now)
	check(text == "Due in 2 days" and tone == "warn", "due soon")
	text, tone = StudyRules.dueText(now + 9 * 86400, now)
	check(text == "Due in 9 days" and tone == "good", "plenty of time")
	text, tone = StudyRules.dueText(now - 86400, now)
	check(tone == "late" and string.find(text, "hand it in when you can", 1, true) ~= nil, "late: the comeback wording, never locked out")
	check(Config.Study.Questions >= 3 and Config.Study.RestSeconds <= 60, "study rounds: a few questions, a short rest")
end

print(string.format("%s %d passed, %d failed", if failed == 0 then "[OK]" else "[!]", passed, failed))
if failed > 0 then
	error("tests failed")
end
