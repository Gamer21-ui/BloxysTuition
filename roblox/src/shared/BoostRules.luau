--!strict
-- Phase 6 boosts, pure rules (tested in roblox/tests). The website works out the same numbers in SQL
-- (supabase/migrations/0041_game_boosts.sql) and applies them before its caps; keep both in step.
--
-- XP boost = tycoon stage curve + best pet's bonus, never above Config.Boosts.MaxXp.
-- Coin boost = a quarter of the XP bonus (1 + (xp - 1) / 4), never above Config.Boosts.MaxCoins.
-- Mini-game winnings are never boosted.
local Config = require(script.Parent.Config)
local Pets = require(script.Parent.PetCatalog)

local BoostRules = {}

-- stagesComplete: 0-7 tycoon stages fully built
function BoostRules.stageXp(stagesComplete: number): number
	local curve = Config.Boosts.StageXp
	local i = math.clamp(math.floor(stagesComplete), 0, #curve - 1)
	return curve[i + 1]
end

-- the best bonus among owned pets (pets don't stack)
function BoostRules.bestPet(owned: { [string]: any }): (string?, number)
	local best, bonus = nil, 0
	for id in owned do
		local p = Pets.ById[id]
		if p and p.xpBonus > bonus then
			best, bonus = id, p.xpBonus
		end
	end
	return best, bonus
end

local function round3(n: number): number
	return math.floor(n * 1000 + 0.5) / 1000
end

function BoostRules.compute(stagesComplete: number, owned: { [string]: any }): (number, number, string?)
	local pet, bonus = BoostRules.bestPet(owned)
	local xp = math.min(Config.Boosts.MaxXp, BoostRules.stageXp(stagesComplete) + bonus)
	local coins = math.min(Config.Boosts.MaxCoins, 1 + (xp - 1) * Config.Boosts.CoinShare)
	return round3(xp), round3(coins), pet
end

return BoostRules
