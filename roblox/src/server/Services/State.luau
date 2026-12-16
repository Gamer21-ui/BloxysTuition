--!strict
-- Builds the snapshot each client sees (balance, tycoon, mini-games) from parts other services
-- register, and pushes it whenever something changes. Clients only ever display it. A snapshot that is the same
-- as the last one sent to that player (apart from the clock) isn't sent again: no network, and no screens redrawn
-- for nothing.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Remotes = require(script.Parent.Remotes)

local State = {}

local providers: { [string]: (Player) -> any } = {}
local pending: { [Player]: boolean } = {}
local lastSent: { [Player]: string } = {}

Players.PlayerRemoving:Connect(function(player)
	lastSent[player] = nil
end)

-- the snapshot as text without its clock, to compare with the last one sent (nil = can't tell: send it)
local function fingerprint(snap: { [string]: any }): string?
	local clock = snap.serverTime
	snap.serverTime = nil
	local ok, text = pcall(HttpService.JSONEncode, HttpService, snap)
	snap.serverTime = clock
	return if ok then text else nil
end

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
			local snap = State.snapshot(player)
			local mark = fingerprint(snap)
			if mark and lastSent[player] == mark then
				return -- nothing changed since the last one
			end
			lastSent[player] = mark :: any
			Remotes.fire(player, "State", snap)
		end
	end)
end

return State
