--!strict
-- Each player's mini-game day: tokens won (all modes and per mode) and games against each opponent.
-- Kept in a DataStore so the caps hold across every server of the game. The website keeps its own
-- count as well and refuses anything over the caps, so a lost save can't be used to win more.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rules = require(ReplicatedStorage.Shared.MiniGameRules)
local Store = require(script.Parent.Store)

local STORE = "MiniGameDaily_v1"

local DailyLedger = {}

local function key(userId: number, day: string): string
	return userId .. ":" .. day
end

local function sanitize(raw: any): Rules.Daily
	local d = Rules.newDaily()
	if type(raw) ~= "table" then
		return d
	end
	d.won = if type(raw.won) == "number" then raw.won else 0
	if type(raw.modes) == "table" then
		for k, v in raw.modes do
			if type(k) == "string" and type(v) == "number" then
				d.modes[k] = v
			end
		end
	end
	if type(raw.vs) == "table" then
		for k, v in raw.vs do
			if type(k) == "string" and type(v) == "number" then
				d.vs[k] = v
			end
		end
	end
	return d
end

-- Today's record. If the DataStore can't be read, the player is treated as capped (safe side).
function DailyLedger.get(userId: number): (Rules.Daily, boolean)
	local ok, raw = Store.get(STORE, key(userId, Rules.dayKey(os.time())))
	if not ok then
		local capped = Rules.newDaily()
		capped.won = math.huge
		return capped, false
	end
	return sanitize(raw), true
end

function DailyLedger.record(userId: number, mode: string, won: number, opponents: { number })
	Store.update(STORE, key(userId, Rules.dayKey(os.time())), function(old)
		return Rules.record(sanitize(old), mode, won, opponents)
	end)
end

return DailyLedger
