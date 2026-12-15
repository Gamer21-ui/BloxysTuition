--!strict
-- Builds the snapshot each client sees (balance, tycoon, mini-games) from parts other services
-- register, and pushes it whenever something changes. Clients only ever display it.
local Remotes = require(script.Parent.Remotes)

local State = {}

local providers: { [string]: (Player) -> any } = {}
local pending: { [Player]: boolean } = {}

function State.provide(key: string, fn: (Player) -> any)
	providers[key] = fn
end

function State.snapshot(player: Player): { [string]: any }
	local out: { [string]: any } = { serverTime = os.time() }
	for key, fn in providers do
		local ok, value = pcall(fn, player)
		if ok then
			out[key] = value
		else
			warn("[State] " .. key .. ": " .. tostring(value))
		end
	end
	return out
end

-- Coalesces bursts of changes into one push per frame.
function State.push(player: Player)
	if pending[player] then
		return
	end
	pending[player] = true
	task.defer(function()
		pending[player] = nil
		if player.Parent then
			Remotes.fire(player, "State", State.snapshot(player))
		end
	end)
end

return State
