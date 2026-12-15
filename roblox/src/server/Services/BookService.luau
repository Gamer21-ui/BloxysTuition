--!strict
-- The Book of Knowledge and Comeback at the hub: touching its light (prompt or click) shows a random motivational
-- message from Shared/Motivation. A short cooldown per player stops spam. It gives nothing: no coins, no tokens.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Motivation = require(ReplicatedStorage.Shared.Motivation)
local Remotes = require(script.Parent.Remotes)

local BookService = {}

local lastAt: { [Player]: number } = {}
local lastIndex: { [Player]: number } = {}
local rng = Random.new()

function BookService.read(player: Player)
	local now = os.clock()
	local at = lastAt[player]
	if at and now - at < Motivation.Cooldown then
		return -- quietly ignore: the message from a moment ago is still on screen
	end
	lastAt[player] = now
	local i = Motivation.pick(lastIndex[player], rng)
	lastIndex[player] = i
	Remotes.toast(player, Motivation.Messages[i], "good")
end

function BookService.start(prompt: ProximityPrompt, click: ClickDetector)
	prompt.Triggered:Connect(BookService.read)
	click.MouseClick:Connect(BookService.read)
	Players.PlayerRemoving:Connect(function(player)
		lastAt[player] = nil
		lastIndex[player] = nil
	end)
end

return BookService
