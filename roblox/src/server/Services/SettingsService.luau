--!strict
-- Per-player game settings kept in a DataStore: the GUI theme choice ("site" follows the theme picked on the
-- website, or one of Theme.PresetOrder) and the music and effects volumes (0 to 1, steps of 0.1). Only looks and
-- sound: nothing here touches coins, tokens or XP.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Remotes = require(script.Parent.Remotes)
local State = require(script.Parent.State)
local Store = require(script.Parent.Store)

local STORE = "Settings_v1"

local SettingsService = {}

local choices: { [Player]: string } = {}
local introSeen: { [Player]: boolean } = {} -- the first-join cinematic and tutorial (client/Intro.luau)
local loaded: { [Player]: boolean } = {}
local volumes: { [Player]: { music: number, effects: number } } = {}

local function valid(choice: any): boolean
	return type(choice) == "string" and table.find(Theme.PresetOrder, choice) ~= nil
end

-- 0..1 in steps of 0.1, or nil if it isn't a number
local function volume(v: any): number?
	if type(v) ~= "number" or v ~= v then
		return nil
	end
	return math.clamp(math.floor(v * 10 + 0.5) / 10, 0, 1)
end

local function volumesOf(player: Player): { music: number, effects: number }
	return volumes[player] or { music = Config.Sounds.DefaultVolume.Music, effects = Config.Sounds.DefaultVolume.Effects }
end

local function save(player: Player, key: string, value: any)
	task.spawn(Store.update, STORE, "u_" .. player.UserId, function(old)
		local t: { [string]: any } = if type(old) == "table" then old :: any else {}
		t[key] = value
		return t
	end)
end

function SettingsService.start()
	State.provide("settings", function(player)
		local v = volumesOf(player)
		return { theme = choices[player] or "site", music = v.music, effects = v.effects, loaded = loaded[player] == true, introSeen = introSeen[player] == true }
	end)
	-- kind "music" | "effects", value 0..1 (not locked in a match: the volume can change any time)
	Remotes.handle("SetVolume", 30, function(player, kind: any, value: any)
		local v = volume(value)
		if (kind ~= "music" and kind ~= "effects") or v == nil then
			return { ok = false, message = "Unknown setting." }
		end
		local cur = volumesOf(player)
		volumes[player] = { music = if kind == "music" then v else cur.music, effects = if kind == "effects" then v else cur.effects }
		State.push(player)
		save(player, kind, v)
		return { ok = true }
	end)
	Remotes.handle("IntroDone", 6, function(player)
		if not introSeen[player] then
			introSeen[player] = true
			save(player, "intro", true)
			State.push(player)
		end
		return { ok = true }
	end)
	Remotes.handle("SetTheme", 20, function(player, choice: any)
		if not valid(choice) then
			return { ok = false, message = "Unknown theme." }
		end
		choices[player] = choice
		State.push(player)
		save(player, "theme", choice)
		return { ok = true }
	end)
	local function onJoin(player: Player)
		local ok, data = Store.get(STORE, "u_" .. player.UserId)
		if not ok then
			-- couldn't read the settings: don't replay the intro on a DataStore hiccup
			introSeen[player] = true
		end
		loaded[player] = true
		State.push(player) -- the client waits for this before deciding to play the intro
		if ok and type(data) == "table" and player.Parent then
			introSeen[player] = data.intro == true
			if valid(data.theme) then
				choices[player] = data.theme
			end
			local m, e = volume(data.music), volume(data.effects)
			if m or e then
				local d = volumesOf(player)
				volumes[player] = { music = m or d.music, effects = e or d.effects }
			end
			State.push(player)
		end
	end
	Players.PlayerAdded:Connect(onJoin)
	for _, p in Players:GetPlayers() do
		task.spawn(onJoin, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		choices[player] = nil
		volumes[player] = nil
		introSeen[player] = nil
		loaded[player] = nil
	end)
end

return SettingsService
