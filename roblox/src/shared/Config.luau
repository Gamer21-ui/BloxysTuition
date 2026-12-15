--!strict
-- Every number the game's rules use, in one place. Change a value here, sync, publish.
-- The website API checks the same rules again on its side; if you change a cap here,
-- change it on the website too (Tutor HQ / econ settings) or the stricter one wins.

local Config = {}

-- Account linking (Phase 4): the website shows a 6-character code that lasts 10 minutes and works once.
Config.Link = {
	CodeLength = 6,
	-- characters the website uses in codes; anything else is rejected before calling the API
	CodeAlphabet = "ABCDEFGHJKMNPQRSTUVWXYZ23456789", -- same as game_link_code() in SQL 0036
	TriesPerMinute = 5,
}

-- Tycoon (Phase 5). The catalog itself (stages, prices, timers) is in TycoonCatalog.
Config.Tycoon = {
	-- how many upgrades can be under construction at the same time
	MaxConcurrentBuilds = 1,
	-- revision questions (Phase 8) can cut a build timer, but never by more than this share of it
	MaxTimerCut = 0.5,
	-- A Level (A2, final year) students get the fast track. Its prices and gates come from the website
	-- (profile.track.cost_percent / gate_divisor, economy rules); CostScale and GateDivisor are only the fallback
	-- for an answer without a track. Keep them equal to the website's (40% and 3.5).
	FastTrackTiers = { A = true } :: { [string]: boolean },
	FastTrack = {
		CostScale = 0.4, -- fallback: stages cost about 40% (8,690 -> about 3,500 coins)
		GateDivisor = 3.5, -- fallback: week-gates are 3.5x shorter
		TimerScale = 1, -- build timers stay the same (set e.g. 0.5 to halve them too)
	},
	-- prices are rounded to this step after scaling, so the fast track shows tidy numbers
	PriceStep = 5,
}

-- Mini-games (Phase 7). Tokens are only ever earned by studying on the website and won/lost here.
-- They are never sold, and there are no Robux rewards anywhere in the game.
-- Since API v2 the WEBSITE decides who pays and what winners get (minigame_start / minigame_finish); these numbers
-- are what the game shows and what the Studio test mode (MockBackend) uses. Keep them equal to the website's.
Config.MiniGames = {
	EntryTokens = 5,
	DailyTokenCap = 30, -- most tokens one student can win from mini-games in a day, all modes together
	SameOpponentPaidGames = 3, -- after this many games today against every opponent in a match, no tokens
	-- Day boundary for the daily caps, in hours from UTC (0 = midnight UTC).
	DayStartUtcOffsetHours = 0,
	Modes = {
		["1v1"] = {
			Label = "1v1",
			MinPlayers = 2,
			MaxPlayers = 2,
			GameTokenCap = 10, -- most one player can win in one game
			Teams = false,
		},
		team = {
			Label = "Team",
			MinPlayers = 3, -- 3 = 2v1: uneven teams are evened out in-game (MiniGameRules.handicap)
			MaxPlayers = 8,
			GameTokenCap = 15,
			Teams = true,
		},
		ffa = {
			Label = "Free-for-all",
			MinPlayers = 3,
			MaxPlayers = 8,
			GameTokenCap = 20,
			Teams = false,
		},
	} :: { [string]: { Label: string, MinPlayers: number, MaxPlayers: number, GameTokenCap: number, Teams: boolean } },
	ModeOrder = { "1v1", "team", "ffa" },
	QueueCountdown = 10, -- seconds to wait for more players once the minimum is reached
	MaxArenas = 6,
}

-- Quiz Battle (Phase 9 mini-game): a short question round from each player's own O/AS/A Level subjects, then a
-- fight on a round stage. Every right answer gives an edge in the fight. Same entry, payouts and caps as the other
-- mini-games (Config.MiniGames); right answers are also sent to the website for its XP and the mistakes tab.
Config.QuizBattle = {
	FightSeconds = 75, -- the fight ends after this; most health left (as a share of their maximum) wins
	BaseDamage = 14, -- damage of one hit with the normal book (the gear tiers multiply it: Config.Edges)
	HitCooldown = 0.55, -- seconds between swings
	Knockback = 45,
	ArenaSize = 70, -- the stage's diameter in studs
}

-- The question round before every mini-game. Each player gets questions from their own O/AS/A Level subjects
-- (general ones if the website has none) and the answers decide their gear tier for the game:
--   tier 3, overpowered: the fastest player with the right answer (only one per match)
--   tier 2, a bit better: right, but not the fastest
--   tier 1, normal gear: wrong, or no answer in time
-- With more than one question (Quiz Battle asks 3), "right" means more than half right, and "fastest" is the
-- most right, then the least time. Tiers are only an edge inside the game: never tokens, coins or XP.
Config.QuestionRound = {
	AnswerSeconds = 12, -- time for each question
	ShowAnswerSeconds = 2, -- the right answer stays on screen this long
}

-- What each tier gives, per game (Fun: change freely; tier 1 should stay "normal").
Config.Edges = {
	-- fights (Quiz Battle, Duel Arena): the book you swing
	fight = {
		{ Name = "Notebook", Health = 100, Damage = 1, Knockback = 1, Reach = 8 },
		{ Name = "Textbook", Health = 125, Damage = 1.3, Knockback = 1.15, Reach = 9 },
		{ Name = "Golden Encyclopedia", Health = 175, Damage = 2, Knockback = 1.6, Reach = 11 },
	},
	-- Falling Tiles: quicker feet, higher jumps, and the top tier gets a safety net (one fall caught)
	falling_tiles = {
		{ Name = "Trainers", Speed = 16, Jump = 7.2, Lives = 0 },
		{ Name = "Spring Shoes", Speed = 19, Jump = 9.5, Lives = 0 },
		{ Name = "Rocket Boots + Safety Net", Speed = 21, Jump = 12, Lives = 1 },
	},
	-- Obby of Knowledge: quicker feet, higher jumps, and the top tier's Hall Pass opens one gate with no question
	obby = {
		{ Name = "Trainers", Speed = 16, Jump = 7.2, Passes = 0 },
		{ Name = "Spring Shoes", Speed = 18, Jump = 9, Passes = 0 },
		{ Name = "Hall Pass + Rocket Boots", Speed = 20, Jump = 10, Passes = 1 },
	},
	-- Orb Rush: an orb magnet (pulls in orbs within this many studs) and points per orb
	orb_rush = {
		{ Name = "Bare hands", Speed = 16, Magnet = 0, Points = 1 },
		{ Name = "Orb Magnet", Speed = 16, Magnet = 7, Points = 1 },
		{ Name = "Mega Magnet", Speed = 19, Magnet = 15, Points = 1.5 },
	},
} :: { [string]: { { [string]: any } } }

-- Obby of Knowledge: a sky course; each gate opens when you answer its question (from the website's question
-- bank for your subjects; general ones if it has none). Wrong = wait, then another question. First to the finish
-- wins; at the time limit, the most gates passed (then who got there first).
Config.Obby = {
	Gates = 4,
	Seconds = 180, -- time limit
	GateSeconds = 15, -- time to answer at a gate
	WrongWaitSeconds = 3, -- after a wrong answer, before the next question
	FallDepth = 20, -- this far below the start = fell off, back to your last gate
}

-- Duel Arena (1v1): face each other on podiums; every round both get a question from their own subjects. The
-- first right answer strikes the other for full damage, a slower right answer for half. Health and strike power come
-- from the fight gear (Config.Edges.fight). Out of health = beaten; after the last round, most health left wins.
Config.Duel = {
	Rounds = 7,
	AnswerSeconds = 10,
	Strike = 30, -- damage of a full strike with the normal book (x the gear's Damage)
	SlowStrike = 0.5, -- a right answer that wasn't first strikes this much
}

-- Sprinting (hold Shift, or the Sprint button on touch screens). Off during mini-games, so matches stay fair.
Config.Sprint = {
	Enabled = true,
	WalkSpeed = 16, -- Roblox's normal speed
	SprintSpeed = 28,
}

-- Riding your pet (press R, or the Ride button): faster than running, and sprinting on top adds a little more.
-- Walk 16 < sprint 28 < ride 30 < ride + sprint 38. Off during mini-games, like sprinting.
Config.Ride = {
	Enabled = true,
	Speed = 30, -- riding
	SprintSpeed = 38, -- riding while holding Shift
	Height = 2.6, -- the pet is scaled to about this tall while ridden (so riders still fit through doors)
	SeatLift = 1.5, -- how far above the pet's back the rider's middle sits
}

-- every speed the game sets for walking about (the movement script only swaps between these)
function Config.moveSpeed(riding: boolean, sprinting: boolean): number
	if riding then
		return if sprinting then Config.Ride.SprintSpeed else Config.Ride.Speed
	end
	return if sprinting then Config.Sprint.SprintSpeed else Config.Sprint.WalkSpeed
end

-- Boosts (Phase 6): what the tycoon and pets add to the XP and coins a student earns on the website.
-- The website applies them first and its caps (daily XP, 175 coins a week) after, so caps always hold.
Config.Boosts = {
	-- XP boost by tycoon stages fully built: 0 .. 7 (week marks are for the normal track)
	StageXp = { 1.0, 1.05, 1.25, 1.5, 1.75, 2.0, 2.25, 2.5 }, -- stage 1 / ~wk2 / ~wk6 / ~wk12 / ~wk20 / ~wk30 / complete
	CoinShare = 0.25, -- coins get a quarter of the XP bonus (2.5x XP -> 1.375x coins)
	MaxXp = 2.75, -- ceiling for stage + pet together (website: economy rule game_boost_xp_max)
	MaxCoins = 1.5,
}

-- Tokens -> coins conversion. The website decides the real rate; these are only shown
-- until the first balance call returns the website's numbers.
Config.Convert = {
	StepTokens = 2,
	CoinsPerToken = 2.5,
}

-- Day and night. One full day (dawn, day, dusk, night) takes CycleMinutes of real time, the same moment for every
-- player on every server. Lamps switch off by day and on at night; other lights dim by day.
Config.DayNight = {
	CycleMinutes = 20, -- change this to make days longer or shorter
	Enabled = true,
}

-- ---------------------------------------------------------------- sound
-- EVERY sound the game plays is here, so it can be swapped in one place. Each entry:
--   id      "rbxassetid://<number>" from the Creator Store (Audio), or a built-in "rbxasset://sounds/..." file.
--           "" = silent (nothing plays; the game carries on).
--   volume  0..1 before the player's own Music / Effects volume (Theme menu)
--   speed   playback speed: >1 higher and shorter, <1 lower and longer (optional, default 1)
--   notes   optional: the same sound again at each of these speeds, `gap` seconds apart (a tiny jingle)
-- Tags in the comments:
--   [BUILT-IN]     a file that ships inside every Roblox client (the ones Roblox's own character sounds use):
--                  free to use, nothing to upload. Works now.
--   [PLACEHOLDER]  a stand-in made from a built-in file, or "" (silent). Works, but REPLACE it with Creator Store
--                  audio: Toolbox > Audio, keep to sounds uploaded by Roblox or marked free to use in experiences
--                  (Roblox's licensed music library), then paste "rbxassetid://<id>" here.
-- Music is always [PLACEHOLDER] "": there is no built-in music, so the game is quiet until music IDs are added.
local PING = "rbxasset://sounds/electronicpingshort.wav" -- [BUILT-IN] classic short ping
local THUD = "rbxasset://sounds/action_jump_land.mp3" -- [BUILT-IN]
local WHOOSH = "rbxasset://sounds/action_swim.mp3" -- [BUILT-IN]
local RUSTLE = "rbxasset://sounds/action_get_up.mp3" -- [BUILT-IN]
local RUMBLE = "rbxasset://sounds/action_falling.mp3" -- [BUILT-IN]

export type SoundEntry = { id: string, volume: number, speed: number?, notes: { number }?, gap: number? }

Config.Sounds = {
	DefaultVolume = { Music = 0.5, Effects = 0.8 }, -- a new player's volumes (they change them in the Theme menu)
	FadeSeconds = 2, -- music cross-fade when you move between areas
	-- farther than this from the hub's centre (studs, flat) you hear the tycoon music: the plots are 550 studs out
	TycoonFrom = 330,
	StepStride = 5, -- studs between your own footstep sounds (only with a Step id of your own)
	PetStride = 7, -- studs between a ridden pet's steps

	Music = {
		Hub = { id = "", volume = 0.35 }, -- [PLACEHOLDER] calm loop for the hub plaza
		Tycoon = { id = "", volume = 0.35 }, -- [PLACEHOLDER] building / campus loop
		MiniGame = { id = "", volume = 0.4 }, -- [PLACEHOLDER] upbeat loop for every mini-game
	} :: { [string]: SoundEntry },

	Effects = {
		-- Footsteps. Step "" = Roblox's own footsteps ([BUILT-IN] "rbxasset://sounds/action_footsteps_plastic.mp3"), which already
		-- speed up when you sprint; they are put on the Effects volume. Give Step a ONE-footstep sound to use your own
		-- instead: then one plays every StepStride studs walked (SprintStep when sprinting, "" = Step a bit higher).
		Step = { id = "", volume = 0.35 }, -- [BUILT-IN] Roblox's footsteps
		SprintStep = { id = "", volume = 0.45, speed = 1.15 },
		-- riding a pet: Roblox's footsteps stop and the pet's steps play instead (every PetStride studs)
		PetStep = { id = THUD, volume = 0.3, speed = 0.75 }, -- [PLACEHOLDER] swap for paws / hooves
		-- money (each different, so you can tell them apart without looking)
		Buy = { id = THUD, volume = 0.5, speed = 1.3, notes = { 1.3, 1.8 }, gap = 0.08 }, -- [PLACEHOLDER] a purchase
		Coins = { id = PING, volume = 0.45, notes = { 1.5, 2 }, gap = 0.07 }, -- [PLACEHOLDER] coins went up
		Tokens = { id = PING, volume = 0.45, notes = { 1.1, 1.4, 1.75 }, gap = 0.06 }, -- [PLACEHOLDER] tokens went up
		-- mini-games
		Victory = { id = PING, volume = 0.6, notes = { 1, 1.26, 1.5, 2 }, gap = 0.12 }, -- [PLACEHOLDER] you won
		Defeat = { id = PING, volume = 0.5, notes = { 1, 0.84, 0.67 }, gap = 0.2 }, -- [PLACEHOLDER] you lost
		-- a hit: lower and louder the more damage it did (SoundKit.hitTone); heard by everyone nearby
		Hit = { id = THUD, volume = 0.6, speed = 1 }, -- [PLACEHOLDER] swap for a punch / book slap
	} :: { [string]: SoundEntry },

	-- a pet now and then says something (every PetEvery seconds, at random, pets within PetHear studs)
	PetEvery = { 8, 16 },
	PetHear = 60,
	Pets = {
		bookworm = { id = RUSTLE, volume = 0.3, speed = 1.8 }, -- [PLACEHOLDER] a page rustle / squeak
		owl = { id = PING, volume = 0.3, notes = { 0.55, 0.5 }, gap = 0.35 }, -- [PLACEHOLDER] hoot hoot
		robocat = { id = PING, volume = 0.3, notes = { 2, 2.4, 2 }, gap = 0.08 }, -- [PLACEHOLDER] robot meow
		phoenix = { id = WHOOSH, volume = 0.35, speed = 1.4 }, -- [PLACEHOLDER] wings / fire
		dragon = { id = RUMBLE, volume = 0.4, speed = 0.5 }, -- [PLACEHOLDER] a low growl
	} :: { [string]: SoundEntry },

	-- button clicks and menus, by GUI theme (Theme.PresetOrder; "site" uses the website theme's own set)
	Clicks = {
		bloxy = { click = { id = PING, volume = 0.25, speed = 1.6 }, open = { id = PING, volume = 0.2, notes = { 1.3, 1.6 }, gap = 0.05 } }, -- [PLACEHOLDER] soft bubbly
		gamer = { click = { id = THUD, volume = 0.35, speed = 1.9 }, open = { id = WHOOSH, volume = 0.25, speed = 1.8 } }, -- [PLACEHOLDER] punchy UI
		retro = { click = { id = PING, volume = 0.25, speed = 2.6 }, open = { id = PING, volume = 0.2, notes = { 2, 2.5, 3 }, gap = 0.04 } }, -- [PLACEHOLDER] 8-bit bleeps
		midnight = { click = { id = PING, volume = 0.2, speed = 1.3 }, open = { id = WHOOSH, volume = 0.2, speed = 1.5 } }, -- [PLACEHOLDER]
		ocean = { click = { id = PING, volume = 0.2, speed = 1.1 }, open = { id = WHOOSH, volume = 0.2, speed = 1.2 } }, -- [PLACEHOLDER] watery
		forest = { click = { id = RUSTLE, volume = 0.25, speed = 2 }, open = { id = RUSTLE, volume = 0.2, speed = 1.5 } }, -- [PLACEHOLDER] leafy
		sunset = { click = { id = PING, volume = 0.2, speed = 0.9 }, open = { id = PING, volume = 0.2, notes = { 0.9, 1.2 }, gap = 0.06 } }, -- [PLACEHOLDER] warm
		grape = { click = { id = PING, volume = 0.2, speed = 1.9 }, open = { id = PING, volume = 0.2, notes = { 1.5, 1.9 }, gap = 0.05 } }, -- [PLACEHOLDER] sparkly
		mono = { click = { id = THUD, volume = 0.25, speed = 2.4 }, open = { id = THUD, volume = 0.2, speed = 1.6 } }, -- [PLACEHOLDER] plain tick
	} :: { [string]: { click: SoundEntry, open: SoundEntry } },
}

return Config
