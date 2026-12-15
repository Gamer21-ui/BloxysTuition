--!strict
-- Pure tycoon rules (no Roblox services), so they run the same on the server, in the client's
-- menu and in the tests under roblox/tests. The server is the only one whose answer counts.

local Config = require(script.Parent.Config)
local Catalog = require(script.Parent.TycoonCatalog)

local Rules = {}

export type Building = {
	id: string,
	startedAt: number,
	finishAt: number,
	duration: number, -- full timer in seconds, before any cut
	cut: number, -- seconds already taken off by revision questions (Phase 8)
}

export type State = {
	built: { [string]: number }, -- upgrade id -> unix time it finished
	building: { Building },
	freeUsed: boolean?, -- the free first build has been taken
}

-- How a student's track changes the tycoon: prices are costPercent % of normal, week-gates are divided by
-- gateDivisor. The website sends both in profile.track (economy rules), so they are read, never hard-coded.
export type Pricing = { fast: boolean, costPercent: number, gateDivisor: number }

export type Student = {
	linked: boolean,
	tier: string?,
	daysEnrolled: number,
	coins: number,
	pricing: Pricing?, -- nil = normal prices and gates
}

function Rules.newState(): State
	return { built = {}, building = {} }
end

Rules.Normal = { fast = false, costPercent = 100, gateDivisor = 1 } :: Pricing

-- Pricing from the website's profile.track ({ name, costPercent, gateDivisor }, see Api.Track). Without one (an
-- answer that doesn't carry it, or nobody linked) the tier decides, with Config.Tycoon.FastTrack as the fallback.
function Rules.pricing(tier: string?, track: any?): Pricing
	if type(track) == "table" and (type(track.costPercent) == "number" or type(track.gateDivisor) == "number") then
		local pct = math.clamp(if type(track.costPercent) == "number" then track.costPercent else 100, 1, 100)
		local div = math.max(1, if type(track.gateDivisor) == "number" then track.gateDivisor else 1)
		return { fast = track.name == "a_fast" or pct < 100 or div > 1, costPercent = pct, gateDivisor = div }
	end
	if tier ~= nil and Config.Tycoon.FastTrackTiers[tier] == true then
		return { fast = true, costPercent = Config.Tycoon.FastTrack.CostScale * 100, gateDivisor = Config.Tycoon.FastTrack.GateDivisor }
	end
	return Rules.Normal
end

function Rules.isFastTrack(pricing: Pricing?): boolean
	return pricing ~= nil and pricing.fast
end

local function roundTo(n: number, step: number): number
	return math.max(step, math.floor(n / step + 0.5) * step)
end

function Rules.cost(upgradeId: string, pricing: Pricing?): number
	local u = Catalog.ById[upgradeId]
	assert(u, "unknown upgrade " .. upgradeId)
	if pricing and pricing.costPercent < 100 then
		return roundTo(u.cost * pricing.costPercent / 100, Config.Tycoon.PriceStep)
	end
	return u.cost
end

function Rules.buildSeconds(upgradeId: string, pricing: Pricing?): number
	local u = Catalog.ById[upgradeId]
	assert(u, "unknown upgrade " .. upgradeId)
	if Rules.isFastTrack(pricing) then
		return math.max(1, math.floor(u.buildSeconds * Config.Tycoon.FastTrack.TimerScale))
	end
	return u.buildSeconds
end

-- days enrolled on the website that a stage needs
function Rules.gateDays(stageIndex: number, pricing: Pricing?): number
	local weeks = Catalog.Stages[stageIndex].weekGate
	return weeks * 7 / (if pricing then pricing.gateDivisor else 1)
end

function Rules.totalCost(pricing: Pricing?): number
	local total = 0
	for id in Catalog.ById do
		total += Rules.cost(id, pricing)
	end
	return total
end

function Rules.isBuilding(state: State, upgradeId: string): Building?
	for _, b in state.building do
		if b.id == upgradeId then
			return b
		end
	end
	return nil
end

function Rules.stageComplete(state: State, stageIndex: number): boolean
	for _, u in Catalog.Stages[stageIndex].upgrades do
		if not state.built[u.id] then
			return false
		end
	end
	return true
end

-- A stage is open when the student has been enrolled long enough and the stage before it is fully built.
-- stages fully built, counted in order (a stage can only start once the one before it is complete)
function Rules.stagesComplete(state: State): number
	local n = 0
	for i in Catalog.Stages do
		if not Rules.stageComplete(state, i) then
			break
		end
		n = i
	end
	return n
end

function Rules.stageOpen(state: State, stageIndex: number, student: Student): (boolean, string?)
	if student.daysEnrolled < Rules.gateDays(stageIndex, student.pricing) then
		local daysLeft = math.ceil(Rules.gateDays(stageIndex, student.pricing) - student.daysEnrolled)
		return false, string.format("Opens in %d day%s", daysLeft, if daysLeft == 1 then "" else "s")
	end
	if stageIndex > 1 and not Rules.stageComplete(state, stageIndex - 1) then
		return false, "Finish " .. Catalog.Stages[stageIndex - 1].name .. " first"
	end
	return true, nil
end

-- Some upgrades sit inside a building, so the building must be finished first.
local NEEDS: { [string]: string } = {
	classroom_walls = "classroom_floor",
	classroom_roof = "classroom_walls",
	smart_board = "classroom_floor",
	bookshelves = "library_hall",
	reading_tables = "library_hall",
	lab_benches = "lab_building",
	specimen_tanks = "lab_building",
	computer_desks = "tech_block",
	server_racks = "tech_block",
	antenna = "tech_block",
	lamp_posts = "front_path",
	clock_tower = "great_hall",
}
Rules.Needs = NEEDS

-- Can this student start building this upgrade now? Returns ok, reason (shown to the student).
-- is the next build the free first one? (nothing built or building yet, and the free one not taken)
function Rules.firstFree(state: State): boolean
	return Config.Tycoon.FirstBuildFree and not state.freeUsed and next(state.built) == nil and #state.building == 0
end

-- what this build costs this student now: 0 for the free first build, else Rules.cost
function Rules.priceFor(state: State, upgradeId: string, pricing: any?): number
	return if Rules.firstFree(state) then 0 else Rules.cost(upgradeId, pricing)
end

function Rules.canBuild(state: State, upgradeId: string, student: Student): (boolean, string?)
	local u = Catalog.ById[upgradeId]
	if not u then
		return false, "Unknown upgrade"
	end
	if not student.linked then
		return false, "Link your account first"
	end
	if state.built[upgradeId] then
		return false, "Already built"
	end
	if Rules.isBuilding(state, upgradeId) then
		return false, "Already being built"
	end
	local stageIndex = Catalog.StageOf[upgradeId]
	local open, why = Rules.stageOpen(state, stageIndex, student)
	if not open then
		return false, why
	end
	local need = NEEDS[upgradeId]
	if need and not state.built[need] then
		return false, "Build " .. Catalog.ById[need].name .. " first"
	end
	if #state.building >= Config.Tycoon.MaxConcurrentBuilds then
		return false, "Your builders are busy"
	end
	local price = Rules.priceFor(state, upgradeId, student.pricing)
	if student.coins < price then
		return false, string.format("Needs %d coins", price)
	end
	return true, nil
end

-- Builds whose timer has run out by `now`.
function Rules.finished(state: State, now: number): { Building }
	local done = {}
	for _, b in state.building do
		if b.finishAt <= now then
			table.insert(done, b)
		end
	end
	return done
end

-- Phase 8 hook: revision questions take time off a running build, never more than
-- Config.Tycoon.MaxTimerCut of the full timer in total. Returns the seconds actually taken off.
function Rules.cutTimer(b: Building, requestedSeconds: number, now: number): number
	if requestedSeconds <= 0 or b.finishAt <= now then
		return 0
	end
	local maxCut = math.floor(b.duration * Config.Tycoon.MaxTimerCut)
	local room = math.max(0, maxCut - b.cut)
	local applied = math.min(math.floor(requestedSeconds), room, b.finishAt - now)
	if applied <= 0 then
		return 0
	end
	b.cut += applied
	b.finishAt -= applied
	return applied
end

-- Phase 8: the website says how much of this build's timer revision answers have cut in total (API "speedup",
-- cut_seconds). Sets the build to that total, never above half its timer and never back down. Returns the seconds
-- newly taken off by this call.
function Rules.setCut(b: Building, totalCut: number, now: number): number
	local maxCut = math.floor(b.duration * Config.Tycoon.MaxTimerCut)
	local target = math.clamp(math.floor(totalCut), 0, maxCut)
	if target <= b.cut or b.finishAt <= now then
		return 0
	end
	local applied = target - b.cut
	b.cut = target
	b.finishAt = b.startedAt + b.duration - target
	return applied
end

-- Merge two saved states (e.g. a save from another server): built wins over building,
-- and a building entry keeps the earliest start so nobody gets a free reset.
function Rules.merge(a: State, b: State): State
	local out = Rules.newState()
	for id, t in a.built do
		out.built[id] = t
	end
	for id, t in b.built do
		out.built[id] = math.min(out.built[id] or t, t)
	end
	local seen: { [string]: Building } = {}
	for _, list in { a.building, b.building } do
		for _, entry in list do
			if not out.built[entry.id] then
				local prev = seen[entry.id]
				if not prev or entry.finishAt < prev.finishAt then
					seen[entry.id] = entry
				end
			end
		end
	end
	for _, entry in seen do
		table.insert(out.building, entry)
	end
	out.freeUsed = a.freeUsed == true or b.freeUsed == true or nil
	table.sort(out.building, function(x: Building, y: Building)
		return x.startedAt < y.startedAt
	end)
	return out
end

return Rules
