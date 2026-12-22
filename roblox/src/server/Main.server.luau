--!strict
-- Starts the game: builds the world in code, then starts each service.
-- Nothing in the game needs placing by hand in Studio (see roblox/README.md).
local Players = game:GetService("Players")

local Hub = require(script.Parent.World.Hub)
local Plots = require(script.Parent.World.Plots)
local Remotes = require(script.Parent.Services.Remotes)
local Profiles = require(script.Parent.Services.Profiles)
local LinkService = require(script.Parent.Services.LinkService)
local EconomyService = require(script.Parent.Services.EconomyService)
local TycoonService = require(script.Parent.Services.TycoonService)
local MiniGameService = require(script.Parent.Services.MiniGameService)
local Boosts = require(script.Parent.Services.Boosts)
local PetService = require(script.Parent.Services.PetService)
local SpeedupService = require(script.Parent.Services.SpeedupService)
local SettingsService = require(script.Parent.Services.SettingsService)
local BookService = require(script.Parent.Services.BookService)
local LeaderboardService = require(script.Parent.Services.LeaderboardService)
local AwardsService = require(script.Parent.Services.AwardsService)
local OwnerService = require(script.Parent.Services.OwnerService)
local DuelPadService = require(script.Parent.Services.DuelPadService)
local IntroService = require(script.Parent.Services.IntroService)
local MistakeService = require(script.Parent.Services.MistakeService)
local EventService = require(script.Parent.Services.EventService)
local StudyService = require(script.Parent.Services.StudyService)
local HomeService = require(script.Parent.Services.HomeService)

local Api = require(script.Parent.Services.Api)

-- the Music and Effects sound groups every sound plays through (each client sets its own volumes on them)
local SoundKit = require(game:GetService("ReplicatedStorage").Shared.SoundKit)
SoundKit.group("Music")
SoundKit.group("Effects")

-- is the website new enough for the v6 actions? (switches them off with a warning if not)
task.spawn(Api.checkVersion)

local hub = Hub.build()
Plots.build(workspace)

LinkService.start()
EconomyService.start()
MiniGameService.start(hub.spawn.CFrame)
TycoonService.start()
Boosts.start()
PetService.start()
SpeedupService.start()
SettingsService.start()
BookService.start(hub.bookPrompt, hub.bookClick, Hub.BookCentre)
LeaderboardService.start(hub.boards)
AwardsService.start()
OwnerService.start()
DuelPadService.start(hub.duelPad, hub.duelBoard)
IntroService.start()
MistakeService.start()
EventService.start()
StudyService.start()
HomeService.start() -- the study flat outside each school (after TycoonService: it waits for the plot)

-- world prompts open the matching panel on that player's screen
hub.linkPrompt.Triggered:Connect(function(player)
	Remotes.fire(player, "Open", "Link")
end)
hub.convertPrompt.Triggered:Connect(function(player)
	Remotes.fire(player, "Open", "Convert")
end)
hub.buildPrompt.Triggered:Connect(function(player)
	Remotes.fire(player, "Open", "Build")
end)
-- the pads open the Games menu: players choose the game there (each pad's mode is on its sign)
for _, pad in hub.queuePads do
	pad.prompt.Triggered:Connect(function(player)
		Remotes.fire(player, "Open", "Games")
	end)
end

local function onJoin(player: Player)
	Profiles.refresh(player, 0)
end
Players.PlayerAdded:Connect(onJoin)
for _, p in Players:GetPlayers() do
	task.spawn(onJoin, p)
end
Players.PlayerRemoving:Connect(function(player)
	Profiles.remove(player)
	Remotes.forget(player)
end)

-- keep balances fresh while people play (coins/tokens can change on the website meanwhile)
task.spawn(function()
	while true do
		task.wait(90)
		for _, p in Players:GetPlayers() do
			task.spawn(Profiles.refresh, p, 60)
		end
	end
end)
