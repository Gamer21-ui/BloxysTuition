--!strict
-- Boosts (Phase 6): the ONLY place a boost is worked out, so it is easy to find and to audit.
--
--   XP boost    = tycoon stage curve (Config.Boosts.StageXp) + the best pet's bonus, at most Config.Boosts.MaxXp
--   coins boost = a quarter of the XP bonus, at most Config.Boosts.MaxCoins
--   mini-games  = never boosted (source "minigame" always returns 1)
--
-- XP and coins are earned on the website, so the website applies the boost (0041_game_boosts.sql) and its caps
-- after it. The game only tells it the inputs, worked out from server data (built stages, owned pets), through
-- Api.setBoost whenever they change. The website recomputes and clamps the numbers itself.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BoostRules = require(ReplicatedStorage.Shared.BoostRules)
local Api = require(script.Parent.Api)
local Profiles = require(script.Parent.Profiles)
local State = require(script.Parent.State)

local Boosts = {}

export type Source = "minigame" | "xp" | "coins"

type Inputs = { stages: number, pets: { [string]: any }, sent: string?, sending: boolean }
local inputs: { [Player]: Inputs } = {}

local function get(player: Player): Inputs
	local i = inputs[player]
	if not i then
		local fresh: Inputs = { stages = 0, pets = {}, sent = nil, sending = false }
		inputs[player] = fresh
		return fresh
	end
	return i
end

function Boosts.compute(player: Player): (number, number, string?)
	local i = get(player)
	return BoostRules.compute(i.stages, i.pets)
end

function Boosts.getMultiplier(player: Player, source: Source): number
	if source == "minigame" then
		return 1
	end
	local xp, coins = Boosts.compute(player)
	return if source == "coins" then coins else xp
end

function Boosts.apply(player: Player, amount: number, source: Source): number
	return math.floor(amount * Boosts.getMultiplier(player, source))
end

-- send the inputs to the website if they changed since the last good send (one request at a time per player)
local function sync(player: Player)
	local i = get(player)
	if i.sending or not Profiles.get(player).balance.linked then
		return
	end
	local _, _, pet = Boosts.compute(player)
	local sig = i.stages .. "|" .. (pet or "")
	if sig == i.sent then
		return
	end
	i.sending = true
	local r = Api.setBoost(player.UserId, i.stages, pet)
	i.sending = false
	if inputs[player] ~= i then
		return -- left meanwhile
	end
	if r.ok then
		i.sent = sig
		local _, _, now = Boosts.compute(player)
		if i.stages .. "|" .. (now or "") ~= sig then
			task.spawn(sync, player) -- changed while sending
		end
	end -- on failure the next change, rejoin or the retry loop sends it again
end

function Boosts.setStages(player: Player, stages: number)
	local i = get(player)
	if i.stages ~= stages then
		i.stages = stages
		State.push(player)
	end
	task.spawn(sync, player)
end

function Boosts.setPets(player: Player, owned: { [string]: any })
	get(player).pets = owned
	State.push(player)
	task.spawn(sync, player)
end

function Boosts.start()
	State.provide("boost", function(player)
		local xp, coins, pet = Boosts.compute(player)
		return { xp = xp, coins = coins, pet = pet, stages = get(player).stages }
	end)
	Profiles.onChanged(function(player)
		task.spawn(sync, player) -- e.g. just linked
	end)
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		inputs[player] = nil
	end)
	-- retry failed sends now and then
	task.spawn(function()
		while true do
			task.wait(60)
			for player in inputs do
				task.spawn(sync, player)
			end
		end
	end)
end

return Boosts
