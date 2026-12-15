--!strict
-- What the server knows about each player's website account this session.
-- The balance always comes from the website (Api); the game never invents or edits coins/tokens itself.
local Api = require(script.Parent.Api)

local Profiles = {}

export type Session = {
	balance: Api.Balance,
	loaded: boolean,
	lastRefresh: number,
	busy: { [string]: boolean }, -- per-action locks so double clicks can't run twice at once
}

local sessions: { [Player]: Session } = {}
local listeners: { (Player) -> () } = {}

local function unlinked(): Api.Balance
	return { linked = false, coins = 0, tokens = 0, daysEnrolled = 0 }
end

function Profiles.get(player: Player): Session
	local s = sessions[player]
	if not s then
		s = { balance = unlinked(), loaded = false, lastRefresh = 0, busy = {} }
		sessions[player] = s
	end
	return s
end

function Profiles.onChanged(fn: (Player) -> ())
	table.insert(listeners, fn)
end

function Profiles.changed(player: Player)
	for _, fn in listeners do
		task.spawn(fn, player)
	end
end

function Profiles.setBalance(player: Player, balance: Api.Balance)
	if not player.Parent then
		return
	end
	local s = Profiles.get(player)
	-- the link/spend answers may not carry every field; keep what we knew
	if balance.tier == nil then
		balance.tier = s.balance.tier
	end
	if balance.name == nil then
		balance.name = s.balance.name
	end
	if balance.daysEnrolled == 0 and s.balance.daysEnrolled > 0 then
		balance.daysEnrolled = s.balance.daysEnrolled
	end
	balance.convertStep = balance.convertStep or s.balance.convertStep
	balance.convertRate = balance.convertRate or s.balance.convertRate
	balance.convertMax = balance.convertMax or s.balance.convertMax
	balance.theme = balance.theme or s.balance.theme
	balance.role = balance.role or s.balance.role
	balance.xp = balance.xp or s.balance.xp
	balance.level = balance.level or s.balance.level
	balance.alltimeXp = balance.alltimeXp or s.balance.alltimeXp
	balance.weekXp = balance.weekXp or s.balance.weekXp
	balance.weekResetsAt = balance.weekResetsAt or s.balance.weekResetsAt
	balance.track = balance.track or s.balance.track
	balance.milestones = balance.milestones or s.balance.milestones
	balance.siteTitle = balance.siteTitle or s.balance.siteTitle
	s.balance = balance
	s.loaded = true
	Profiles.changed(player)
end

-- Ask the website for a fresh balance. Calls closer than minGap seconds reuse the last answer.
function Profiles.refresh(player: Player, minGap: number?): (boolean, string?)
	local s = Profiles.get(player)
	if os.clock() - s.lastRefresh < (minGap or 5) then
		return true, nil
	end
	s.lastRefresh = os.clock()
	local r, balance = Api.profile(player.UserId)
	if r.ok and balance then
		Profiles.setBalance(player, balance)
		return true, nil
	end
	if not s.loaded then
		s.loaded = true
		Profiles.changed(player)
	end
	return false, r.error
end

-- Run fn while holding a per-player lock called `name`. Returns false if it is already running.
function Profiles.withLock(player: Player, name: string, fn: () -> ()): boolean
	local s = Profiles.get(player)
	if s.busy[name] then
		return false
	end
	s.busy[name] = true
	local ok, err: any = pcall(fn)
	s.busy[name] = nil
	if not ok then
		error(err, 0)
	end
	return true
end

function Profiles.remove(player: Player)
	sessions[player] = nil
end

return Profiles
