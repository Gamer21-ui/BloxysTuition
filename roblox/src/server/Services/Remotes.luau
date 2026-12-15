--!strict
-- Creates the RemoteFunctions/RemoteEvents listed in Shared/Net and wraps handlers with
-- a per-player rate limit and a pcall, so a bad request from a client can never break the server.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)

local Remotes = {}

local folder = Instance.new("Folder")
folder.Name = Net.FolderName

local functions: { [string]: RemoteFunction } = {}
local events: { [string]: RemoteEvent } = {}
for _, name in Net.Functions do
	local rf = Instance.new("RemoteFunction")
	rf.Name = name
	rf.Parent = folder
	functions[name] = rf
end
for _, name in Net.Events do
	local re = Instance.new("RemoteEvent")
	re.Name = name
	re.Parent = folder
	events[name] = re
end
folder.Parent = ReplicatedStorage

-- player -> remote name -> list of recent call times
local calls: { [Player]: { [string]: { number } } } = {}

local function allowed(player: Player, name: string, perMinute: number): boolean
	local now = os.clock()
	local byName = calls[player]
	if not byName then
		byName = {}
		calls[player] = byName
	end
	local list: { number } = byName[name] or {}
	local kept = {}
	for _, t in list do
		if now - t < 60 then
			table.insert(kept, t)
		end
	end
	if #kept >= perMinute then
		byName[name] = kept
		return false
	end
	table.insert(kept, now)
	byName[name] = kept
	return true
end

function Remotes.forget(player: Player)
	calls[player] = nil
end

-- handler(player, ...) must return a table; anything else (or an error) becomes { ok = false }
function Remotes.handle(name: string, perMinute: number, handler: (Player, ...any) -> { [string]: any })
	local rf = functions[name]
	assert(rf, "no remote function " .. name)
	rf.OnServerInvoke = function(player: Player, ...)
		if not allowed(player, name, perMinute) then
			return { ok = false, message = "Slow down a little." }
		end
		if Net.LockedInMatch[name] and player:GetAttribute("InMatch") then
			return { ok = false, message = "Finish your game first." }
		end
		local ok, result = pcall(handler, player, ...)
		if not ok then
			warn("[Remotes] " .. name .. " failed for " .. player.Name .. ": " .. tostring(result))
			return { ok = false, message = "Something went wrong. Try again." }
		end
		if type(result) ~= "table" then
			return { ok = false, message = "Something went wrong." }
		end
		return result
	end
end

function Remotes.fire(player: Player, name: string, ...: any)
	local re = events[name]
	assert(re, "no remote event " .. name)
	re:FireClient(player, ...)
end

function Remotes.fireAll(name: string, ...: any)
	events[name]:FireAllClients(...)
end

function Remotes.toast(player: Player, text: string, kind: string?)
	Remotes.fire(player, "Toast", text, kind or "info")
end

return Remotes
