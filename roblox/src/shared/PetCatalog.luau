--!strict
-- Pets (Phase 6): bought once with coins (like tycoon upgrades), follow you around, and the best one you own
-- adds its bonus to your XP boost. One builder module each in Server/Builders/Pets/<builder>.luau.
-- Keep xpBonus in step with game_pet_xp_bonus() in supabase/migrations/0041_game_boosts.sql.
export type Pet = { id: string, name: string, blurb: string, cost: number, xpBonus: number, builder: string }

local Pets = {}

Pets.List = {
	{ id = "bookworm", name = "Bookworm", blurb = "A tiny worm in glasses.", cost = 100, xpBonus = 0.05, builder = "Bookworm" },
	{ id = "owl", name = "Study Owl", blurb = "Wise, and up late with you.", cost = 250, xpBonus = 0.1, builder = "Owl" },
	{ id = "robocat", name = "Robo-Cat", blurb = "Runs on curiosity.", cost = 500, xpBonus = 0.2, builder = "RoboCat" },
	{ id = "phoenix", name = "Phoenix", blurb = "The comeback, with wings.", cost = 900, xpBonus = 0.35, builder = "Phoenix" },
	{ id = "dragon", name = "Scholar Dragon", blurb = "Guards a hoard of notes.", cost = 1500, xpBonus = 0.5, builder = "Dragon" },
} :: { Pet }

Pets.ById = {} :: { [string]: Pet }
for _, p in Pets.List do
	Pets.ById[p.id] = p
end

return Pets
