--!strict
-- The mini-games players can choose from, with the modes each one has, how many questions its question round
-- asks, and which gear tiers (Config.Edges) it uses. Shared: the Games menu shows the same list the server runs.
local Config = require(script.Parent.Config)

export type Game = {
	id: string,
	label: string,
	blurb: string,
	modes: { [string]: boolean },
	questions: number, -- in the question round before the game
	edges: string, -- key in Config.Edges
	edgeText: { string }, -- what tiers 1, 2, 3 give, for the screens
}

local Catalog = {}

local function fightText(): { string }
	local out = {}
	for _, e in Config.Edges.fight do
		table.insert(out, string.format("%s: %d health, %gx hits", e.Name, e.Health, e.Damage))
	end
	return out
end

local function tilesText(): { string }
	local out = {}
	for _, e in Config.Edges.falling_tiles do
		table.insert(out, string.format("%s: speed %d, jump %g%s", e.Name, e.Speed, e.Jump, if e.Lives > 0 then ", catches " .. e.Lives .. " fall" else ""))
	end
	return out
end

local function obbyText(): { string }
	local out = {}
	for _, e in Config.Edges.obby do
		table.insert(out, string.format("%s: speed %d, jump %g%s", e.Name, e.Speed, e.Jump, if e.Passes > 0 then ", opens " .. e.Passes .. " gate free" else ""))
	end
	return out
end

local function orbText(): { string }
	local out = {}
	for _, e in Config.Edges.orb_rush do
		table.insert(out, if e.Magnet > 0 then string.format("%s: pulls orbs from %d studs, %gx points", e.Name, e.Magnet, e.Points) else e.Name .. ": grab orbs yourself")
	end
	return out
end

local function pushText(): { string }
	local out = {}
	for _, e in Config.Edges.push do
		table.insert(out, string.format("%s: %gx push, every %gs", e.Name, e.Power, e.Cooldown))
	end
	return out
end

Catalog.List = {
	{
		id = "falling_tiles", label = "Falling Tiles", questions = Config.QuestionRound.Questions, edges = "falling_tiles", edgeText = tilesText(),
		blurb = "Tiles drop away. Keep moving. Last one standing wins.",
		modes = { ["1v1"] = true, team = true, ffa = true },
	},
	{
		id = "orb_rush", label = "Orb Rush", questions = Config.QuestionRound.Questions, edges = "orb_rush", edgeText = orbText(),
		blurb = "Grab as many orbs as you can in 60 seconds. Gold ones are worth 3.",
		modes = { ["1v1"] = true, team = true, ffa = true },
	},
	{
		id = "quiz_battle", label = "Quiz Battle", questions = Config.QuestionRound.Questions, edges = "fight", edgeText = fightText(),
		blurb = "Answer the questions, then battle with your book on a floating stage. Knock them off!",
		modes = { ["1v1"] = true, team = true, ffa = true },
	},
	{
		id = "obby", label = "Obby of Knowledge", questions = Config.QuestionRound.Questions, edges = "obby", edgeText = obbyText(),
		blurb = "A sky course with question gates: answer right to pass. First to the finish wins.",
		modes = { ["1v1"] = true, team = true, ffa = true },
	},
	{
		id = "push_off", label = "Push Off", questions = Config.QuestionRound.Questions, edges = "push", edgeText = pushText(),
		blurb = "Push everyone off a shrinking platform. The most right answers, fastest, give the strongest push. Last one standing wins.",
		modes = { ["1v1"] = true, team = true, ffa = true },
	},
	{
		id = "duel", label = "Duel Arena", questions = Config.QuestionRound.Questions, edges = "fight", edgeText = fightText(),
		blurb = "A revision duel: each round, the first right answer strikes. Push them off the ring too. Last one with health wins. 1v1 only.",
		modes = { ["1v1"] = true },
	},
} :: { Game }

Catalog.ById = {} :: { [string]: Game }
for _, g in Catalog.List do
	Catalog.ById[g.id] = g
end

-- the game's name for the website (minigame_start `game`, quiz_answers `game`: a-z 0-9 _, shown on the
-- student's Mistakes page as "Roblox: <name>")
function Catalog.siteGame(gameId: string): string
	return if gameId == "duel" then "duel_arena" else gameId
end

-- one queue per game and mode
function Catalog.key(gameId: string, mode: string): string
	return gameId .. "/" .. mode
end

function Catalog.parse(key: string): (string?, string?)
	local g, m = string.match(key, "^([%w_]+)/([%w_]+)$")
	return g, m
end

function Catalog.valid(gameId: any, mode: any): boolean
	if type(gameId) ~= "string" or type(mode) ~= "string" then
		return false
	end
	local g = Catalog.ById[gameId]
	return g ~= nil and g.modes[mode] == true and Config.MiniGames.Modes[mode] ~= nil
end

return Catalog
