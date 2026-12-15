--!strict
-- Per-player game settings kept in a DataStore. For now: the GUI theme choice ("site" follows the theme picked
-- on the website, or one of Theme.PresetOrder). Only looks: nothing here touches coins, tokens or XP.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Shared.Theme)
local Remotes = require(script.Parent.Remotes)
local State = require(script.Parent.State)
local Store = require(script.Parent.Store)

local STORE = "Settings_v1"

local SettingsService = {}

local choices: { [Player]: string } = {}

local function valid(choice: any): boolean
	return type(choice) == "string" and table.find(Theme.PresetOrder, choice) ~= nil
end

function SettingsService.start()
	State.provide("settings", function(player)
		return { theme = choices[player] or "site" }
	end)
	Remotes.handle("SetTheme", 20, function(player, choice: any)
		if not valid(choice) then
			return { ok = false, message = "Unknown theme." }
		end
		choices[player] = choice
		State.push(player)
		task.spawn(Store.update, STORE, "u_" .. player.UserId, function(old)
			local t: { [string]: any } = if type(old) == "table" then old :: any else {}
			t.theme = choice
			return t
		end)
		return { ok = true }
	end)
	local function onJoin(player: Player)
		local ok, data = Store.get(STORE, "u_" .. player.UserId)
		if ok and type(data) == "table" and valid(data.theme) and player.Parent then
			choices[player] = data.theme
			State.push(player)
		end
	end
	Players.PlayerAdded:Connect(onJoin)
	for _, p in Players:GetPlayers() do
		task.spawn(onJoin, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		choices[player] = nil
	end)
end

return SettingsService
