--!strict
-- Boosts (Phase 6, later): tycoon stage and pets will give a multiplier here.
-- This is the ONLY place a boost may be worked out, so it is easy to find and to audit.
--
-- Rules that must stay true when this is filled in:
--   * Mini-game winnings are never boosted (source "minigame" always returns 1).
--   * The multiplier is worked out on the server from server data only (built stages, owned pets).
--   * Whatever it boosts, the website applies its own caps afterwards.

local Boosts = {}

export type Source = "minigame" | "study" | "tycoon"

function Boosts.getMultiplier(player: Player, source: Source): number
	if source == "minigame" then
		return 1
	end
	-- Phase 6: e.g. 1 + 0.02 * stagesComplete(player) + petBonus(player), capped.
	return 1
end

function Boosts.apply(player: Player, amount: number, source: Source): number
	return math.floor(amount * Boosts.getMultiplier(player, source))
end

return Boosts
