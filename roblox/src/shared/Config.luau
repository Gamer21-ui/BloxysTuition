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
	-- a student's very first build costs nothing (no website spend); it still takes its time (the tutorial shows
	-- how right answers cut it). Once per player, saved with their school.
	FirstBuildFree = true,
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
-- Every game's round asks Questions questions (more than one), so "right" means more than half right, and
-- "fastest" is the most right, then the least time. Tiers are only an edge inside the game: never tokens, coins or XP.
Config.QuestionRound = {
	Questions = 3, -- questions before the gear is given, in every mini-game (keep it 2 or more)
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
	-- the push glove (Push Off, Falling Tiles, Duel Arena): how hard it pushes (x Config.Push.Speed), seconds between
	-- pushes and how far it reaches. The best question round gives the strongest push, the worst the weakest.
	push = {
		{ Name = "Push Glove", Power = 1, Cooldown = 1.3, Reach = 7 },
		{ Name = "Big Push Glove", Power = 1.35, Cooldown = 1.1, Reach = 8 },
		{ Name = "Mega Push Glove", Power = 1.8, Cooldown = 0.9, Reach = 9.5 },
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
	-- the push glove is out during the duel too (Config.Push): pushed off the ring = this share of your duel
	-- health lost, and back onto your podium
	RingOut = 0.15,
}

-- The push (Shared/PushRules, server MiniGames/Push): click to push whoever is in front of you. Everything runs on
-- the server; the caps below keep it funny without flinging anyone forever.
Config.Push = {
	Speed = 48, -- sideways speed of a normal push (studs/s), x the glove's Power (Config.Edges.push)
	Lift = 16, -- and a little upwards
	MaxSpeed = 95, -- [cap] no push, chain or float ever moves anyone faster than this
	Seconds = 0.2, -- [cap] how long the push force acts; after that it's just the character falling
	Cone = 0.35, -- who counts as "in front": the dot product with where you look (0.35 = about 70 degrees each side)
	Immune = 0.9, -- [cap] seconds a pushed player can't be pushed again (no juggling)
	-- chain pushes: a pushed player who bumps into another pushes them too, with some of the force
	ChainShare = 0.6,
	ChainDepth = 2, -- [cap] at most this many bumps after the first push
	ChainRadius = 3.6, -- studs between two players that counts as a bump
	ChainMinSpeed = 18, -- slower than this, a pushed player no longer bumps anyone
	-- now and then a push makes the target sit in the air for a moment, then fall
	FloatChance = 0.15,
	FloatHeight = 5,
	FloatSeconds = 1.2, -- [cap] in the air at most this long
	FloatCooldown = 8, -- [cap] seconds before the same player can float again
}

-- Push Off: everyone gets a push glove on a round platform that shrinks ring by ring. Pushed off = out (team mode:
-- uneven teams give the smaller side extra lives, as in Falling Tiles). Last one (or team) standing wins.
Config.PushOff = {
	Rings = { 64, 52, 40, 30, 20 }, -- the platform's discs, outside in (diameters); the outer one drops first
	ShrinkFrom = 30, -- seconds after the start before the first ring drops
	ShrinkEvery = 20, -- then one ring every this many seconds (the last disc always stays)
	WarnSeconds = 3, -- a ring flashes this long before it drops
	Seconds = 140, -- time limit: whoever is still on then shares the win
	FallDepth = 14, -- this far below the platform = out
}

-- Mistakes come back: a question a student got wrong in a question round comes back in a later one, ReturnAfterDays
-- days later, until they get it right (wrong again = another ReturnAfterDays). Kept per student in a DataStore.
Config.Mistakes = {
	ReturnAfterDays = 3,
	PerRound = 2, -- at most this many returning mistakes in one question round (and at most half of it, rounded up)
	Keep = 40, -- at most this many saved per student (the oldest go first)
}

-- The study apartment (Shared/HomeCatalog): sitting at your flat's study desk or study PC opens the study screen.
Config.Study = {
	Questions = 5, -- questions in one round started from the study screen
	AnswerSeconds = 25, -- time for each (a calm practice round, longer than a mini-game's)
	RestSeconds = 20, -- after a round, before the next one can start
	Notes = 20, -- notes asked for at a time (the website gives at most 20, a random mix)
	NotesKeepSeconds = 300, -- a player's notes are kept this long before asking again
	HomeworkKeepSeconds = 120, -- the homework list is kept this long before asking again
}

-- Tutor events, switched on in the website's Tutor HQ and read with the game API's `events` action
-- ({ double_xp, live_quiz_at }, for the whole game); missing, or the call failing, = off. Every server asks every
-- PollSeconds (the website allows 120 calls a minute from all servers together).
-- Exam week double XP: the WEBSITE does the doubling (quiz_answers, duel_result and study XP answer already
-- doubled, still under its daily game XP cap), stacking on the boost: a student at the 2.75x cap earns 5.5x. The game
-- never doubles anything: it shows a banner and the numbers exactly as the website gives them.
Config.Events = {
	PollSeconds = 20,
	-- the live quiz in the hub: when the tutor presses Start live quiz, live_quiz_at is that moment and stays set
	-- for 10 minutes. Each server runs it once per press: everyone who isn't in a match answers the same number of
	-- questions (each from their own subjects, mistakes due first)
	LiveQuiz = {
		LeadInSeconds = 10, -- "Live quiz in 10 seconds!" before the first question
		Questions = 5,
		AnswerSeconds = 15,
		ShowAnswerSeconds = 3,
		LateSeconds = 600, -- a server that sees the press later than this leaves it (the website's live_quiz_minutes)
	},
}

-- Sprinting (hold Shift, or the Sprint button on touch screens). Off during mini-games, so matches stay fair.
-- The owner's look (see Owner.luau). The server marks as owner: the website's tutor account (role "tutor") when
-- linked, the account the place is published on (a user, not a group), and any UserId listed here.
Config.Owner = {
	UserIds = {} :: { number }, -- FunnyBlox's Roblox UserId can go here too (Studio step 2 in the README)
	Tag = "OWNER",
	Gold = { Color3.fromRGB(146, 64, 14), Color3.fromRGB(217, 119, 6), Color3.fromRGB(250, 204, 21) },
	TagColor = Color3.fromRGB(250, 204, 21), -- the "OWNER" pill (#facc15), text #422006
	TagText = Color3.fromRGB(66, 32, 6),
	Rainbow = {
		Color3.fromRGB(250, 204, 21), Color3.fromRGB(249, 115, 22), Color3.fromRGB(236, 72, 153),
		Color3.fromRGB(168, 85, 247), Color3.fromRGB(59, 130, 246), Color3.fromRGB(34, 197, 94), Color3.fromRGB(250, 204, 21),
	},
	ShineSeconds = 2.5, -- like the website's fb-shine
	SpinSeconds = 3, -- like fb-spin
}

-- The 1v1 pad in the hub (Rivals-style): stand on it, choose what you want to be asked (all your subjects, some,
-- one, or chapters), and you're matched with someone whose choice overlaps. The match is a Duel Arena 1v1.
Config.DuelPad = {
	Angle = 112.5, -- where it stands in the plaza (degrees, between two plot roads)
	Distance = 25, -- studs from the centre
	Radius = 7, -- standing within this many studs of its centre counts as on the pad
	Chapters = 24, -- chapter buttons per subject (1..Chapters)
	-- shown when the website hasn't said which subjects a player takes (not linked, or none chosen)
	DefaultSubjects = { "accounting", "biology", "business", "computer-science", "economics" },
}

-- The first-join cinematic and tutorial (Shared/CinematicTiming, client/Intro.luau): a fixed timeline written for
-- the intro track (Music.Intro, 1:52.86), in seconds into the track. The camera tours the academy, the titles land
-- on their marks, and the track keeps playing (looped, a little quieter) through the tutorial, then fades into the
-- day/night music. If the track doesn't load, the same timeline runs in silence, FallbackSpeed times as fast.
Config.Cinematic = {
	TrackSeconds = 112.86, -- the track the timeline was written for (Output warns if the loaded one differs)
	LoadWait = 6, -- seconds to wait (on black) for the track to load before running without it
	FallbackSpeed = 2, -- no track: the silent cinematic runs this many times faster
	-- the timeline
	FadeIn = 3, -- 0..3 the bars slide in and the picture fades up from black
	-- 3..12 wide aerial, drifting round; 12..31 fly past what the tutorial will explain (Tours[1]);
	-- 31..34 on toward the plaza, speeding up; 34..42 swoop onto the plaza (the Camera keys below)
	TitleAt = 42, -- on the strong cue: the gold "Welcome to Bloxy's Academy" pops, scale-up and glow
	SubtitleAt = 43.5, -- "The comeback starts now"
	TitlesOutAt = 62, -- 44..62 a slow orbit of the plaza under the titles; 62..68 the titles fade, still orbiting
	TitlesOutSeconds = 6,
	StoryAt = 84, -- 68..84 more features (Tours[2]); 84 on the soft outro, "Your story starts here..." is typed
	TypeSeconds = 2.5,
	BlackAt = 100, -- 84..100 the camera cranes up and away from the plaza; 100..106 the words fade, to black
	BarsOutAt = 106, -- 106..End the bars open and the picture fades up on the tutorial's first shot
	End = 112.86, -- the tutorial starts
	-- Fly-pasts: the server says where each spot is (IntroLook "tour"). Each stretch: face = which way the camera
	-- looks ("out" from the plaza centre, "in" toward it, "+z" along +Z), sweep = degrees it turns round the spot,
	-- dist / height = times the spot's size. A group's first stretch glides in from the Camera path over `glide`
	-- seconds; between stretches the picture dips to black for DipSeconds either side of the cut; after the last
	-- stretch the camera speeds on to the Camera path at the group's outTo. A spot the server doesn't send is left
	-- out (its neighbours take its time); a group with none leaves the Camera keys to run.
	Tours = {
		{ -- 12..34: what the tutorial explains
			outTo = 34,
			stretches = {
				{ spot = "plot", from = 12, to = 18.5, face = "out", sweep = 30, dist = 0.95, height = 0.42, glide = 4.5 }, -- the player's plot (plot 1 as a sample)
				{ spot = "arenas", from = 18.5, to = 26.5, face = "+z", sweep = 0, dist = 1.05, height = 0.42, glide = 0 }, -- along the arena row in the sky
				{ spot = "pad", from = 26.5, to = 31, face = "in", sweep = 50, dist = 2.4, height = 2, glide = 0 }, -- round the 1v1 pad
			},
		},
		{ -- 68..84: the rest of the plaza, before the story line
			outTo = 84,
			stretches = {
				{ spot = "book", from = 68, to = 72.5, face = "+z", sweep = 120, dist = 1.6, height = 0.2, glide = 1.5 }, -- round the Book of Knowledge and Comeback
				{ spot = "kiosks", from = 72.5, to = 77, face = "out", sweep = 0, dist = 0.55, height = 0.45, glide = 0 }, -- past the Link, Build and Convert kiosks
				{ spot = "match", from = 77, to = 81, face = "out", sweep = 0, dist = 0.55, height = 0.4, glide = 0 }, -- past the three match pads
			},
		},
	} :: { { outTo: number, stretches: { { spot: string, from: number, to: number, face: string, sweep: number, dist: number, height: number, glide: number } } } },
	DipSeconds = 0.45,
	-- the camera's path round the plaza: a = angle in degrees (0 = the +Z side, where plot 1 is), r = distance from
	-- the plaza centre, h = height, y = the height it looks at (always at the centre). Each key's ease shapes the
	-- move that ends there: sine (smooth), linear (steady drift), in (speeding up), out (landing). The fly-pasts
	-- take over 12..34 and 68..84 (the keys there only run when the server sent no spots).
	Camera = {
		{ t = 0, a = -42, r = 1000, h = 820, y = 0 },
		{ t = 3, a = -39, r = 995, h = 815, y = 0, ease = "linear" },
		{ t = 12, a = -10, r = 950, h = 780, y = 0, ease = "sine" },
		{ t = 24, a = 15, r = 700, h = 230, y = 10, ease = "sine" },
		{ t = 34, a = 32, r = 260, h = 95, y = 8, ease = "in" },
		{ t = 42, a = 0, r = 92, h = 34, y = 6, ease = "out" },
		{ t = 62, a = -50, r = 104, h = 40, y = 7, ease = "sine" },
		{ t = 68, a = -66, r = 112, h = 44, y = 7, ease = "linear" },
		{ t = 84, a = 40, r = 175, h = 70, y = 6, ease = "sine" },
		{ t = 100, a = 78, r = 240, h = 150, y = 4, ease = "sine" },
		{ t = 106, a = 88, r = 260, h = 175, y = 4, ease = "linear" },
	} :: { { t: number, a: number, r: number, h: number, y: number, ease: string? } },
	-- the tutorial
	TutorialVolume = 0.7, -- share of the intro track's volume while the tutorial is on
	FadeSeconds = 2.5, -- the track fades out into the day/night music when the tutorial ends (0.8 s on Skip)
	Unlock = { -- seconds each tutorial card stays before Next unlocks
		School = 10,
		Build = 8,
		Game = 7, -- each mini-game
		Pad = 8,
		Ready = 5,
	},
}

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
	-- the night sky (client DayNight): stars, and a slow aurora of a few glowing ribbons. Light on performance:
	-- the aurora is 3 ribbons (Beams), moved a little 10 times a second, only while it's night.
	Stars = 3000, -- Sky.StarCount at full night (Roblox draws them; 0 by day)
	Aurora = true,
	AuroraHeight = 700, -- studs above the hub
	AuroraColors = { Color3.fromRGB(64, 255, 170), Color3.fromRGB(80, 200, 255), Color3.fromRGB(190, 120, 255) },
}

-- ---------------------------------------------------------------- sound
-- EVERY sound the game plays is here, so it can be swapped in one place. Each entry:
--   id      "rbxassetid://<number>" from the Creator Store (Studio: Toolbox > Audio), or a built-in
--           "rbxasset://sounds/..." file. "" = SILENT: nothing plays and the game carries on.
--   volume  0..1, before the player's own Music / Effects volume (Theme menu)
--   speed   playback speed (optional, default 1). Left at 1 so sounds keep their natural pitch.
-- The aim is a plain, normal Roblox feel: quiet, few sounds, nothing pitched up or repeated.
-- Tags in the comments:
--   [ROBLOX]  a sound file built into every Roblox client: one of the files Roblox's own character sounds use
--             (jump, landing, footsteps...). Free to use, nothing to upload. Works now.
--   [CANDIDATE] an id picked from the Creator Store but not yet heard in game: test it in Studio (README, "Sound
--             IDs to test") and swap it for another id if it fails to load, is too loud or doesn't fit.
--   [SILENT]  "" on purpose: there is no fitting built-in sound. PICK ONE in Studio: Toolbox > Audio, choose a sound
--             uploaded by Roblox (or marked free to use in experiences; music from Roblox's licensed library), copy
--             its ID and paste "rbxassetid://<id>" here.
local LANDING = "rbxasset://sounds/action_jump_land.mp3" -- [ROBLOX] the soft thud when a character lands
local WHOOSH = "rbxasset://sounds/action_jump.mp3" -- [ROBLOX] the short soft whoosh of a character's jump

--   range   optional: how far away (studs) a sound in the world can be heard (default 90)
export type SoundEntry = { id: string, volume: number, speed: number?, notes: { number }?, gap: number?, range: number? }

Config.Sounds = {
	DefaultVolume = { Music = 0.4, Effects = 0.5 }, -- a new player's volumes (they change them in the Theme menu)
	FadeSeconds = 4, -- music cross-fade (day to night, into and out of a match)
	NightFrom = 0.5, -- Day music below this much night (DayCycle.night: 0 = full day, 1 = full night), Night above
	StepStride = 5, -- studs between your own footstep sounds (only with a Step id of your own)
	PetStride = 7, -- studs between a ridden pet's steps (only with a PetStep id)

	-- Background music follows the day and night cycle (Config.DayNight) everywhere outside a match.
	-- Suggested free, licence-clear tracks to upload are listed in roblox/README.md ("Sound").
	Music = {
		Day = { id = "rbxassetid://9043887091", volume = 0.25 }, -- [CANDIDATE] one calm, chill loop for the daytime
		Night = { id = "rbxassetid://123133493743759", volume = 0.18 }, -- [CANDIDATE] a softer, quieter loop for the night
		MiniGame = { id = "rbxassetid://9042113917", volume = 0.25 }, -- [CANDIDATE] a light, a bit livelier loop during a match
		Intro = { id = "rbxassetid://128100561912476", volume = 0.5 }, -- [UPLOADED] the first-join cinematic (plays once; Config.Cinematic times it)
	} :: { [string]: SoundEntry },

	Effects = {
		-- Footsteps: Roblox's own (they already speed up when you sprint, and keep playing while riding), on the
		-- Effects volume. Give Step a ONE-footstep sound to use your own instead (one every StepStride studs).
		Step = { id = "", volume = 0.3 }, -- [ROBLOX] "" = Roblox's own footsteps
		SprintStep = { id = "", volume = 0.35 }, -- only with a Step of your own ("" = Step)
		PetStep = { id = "", volume = 0.25 }, -- [SILENT] riding: "" keeps Roblox's footsteps; an id replaces them
		-- money: each its own sound once picked, so they can be told apart
		Buy = { id = "rbxassetid://5245661723", volume = 0.35 }, -- [CANDIDATE] a purchase went through (tycoon upgrade, pet)
		Coins = { id = "rbxassetid://6787582810", volume = 0.3 }, -- [CANDIDATE] coins went up (a coin / collect sound)
		Tokens = { id = "rbxassetid://330274138", volume = 0.3 }, -- [CANDIDATE] tokens went up (a different collect sound)
		-- mini-games: the end of a match (to you)
		Victory = { id = "rbxassetid://82897079787083", volume = 0.4 }, -- [CANDIDATE] you came first
		Defeat = { id = "rbxassetid://5188022160", volume = 0.3 }, -- [CANDIDATE] you didn't
		-- every match: the countdown and the start (to everyone in it), answers in the question rounds, duel
		-- rounds and obby gates (to you), and being out (to you)
		Countdown = { id = "rbxassetid://137478153", volume = 0.2 }, -- [CANDIDATE] each "3, 2, 1" tick: a soft tick
		Go = { id = "rbxassetid://76932672222714", volume = 0.25 }, -- [CANDIDATE] the match starts: a short bright tone
		Correct = { id = "rbxassetid://158050602", volume = 0.25 }, -- [CANDIDATE] a right answer: a soft rising chime
		Wrong = { id = "rbxassetid://18435662576", volume = 0.2 }, -- [CANDIDATE] a wrong answer: a soft low tone (not a buzzer)
		Knockout = { id = "rbxassetid://127539968829015", volume = 0.3 }, -- [CANDIDATE] you're out: knocked off, out of health, fell
		-- battles (Duel Arena, Quiz Battle): heard in the world near the fighters
		Shot = { id = WHOOSH, volume = 0.22 }, -- [ROBLOX] a strike flies (the duel's book bolt): a laser shot fits
		Swing = { id = WHOOSH, volume = 0.18 }, -- [ROBLOX] a book swing in Quiz Battle
		-- a hit: a soft thud, a little lower and louder the more damage (SoundKit.hitTone keeps it subtle)
		Hit = { id = LANDING, volume = 0.25 }, -- [ROBLOX]
		RoundWin = { id = "rbxassetid://82897079787083", volume = 0.3 }, -- [CANDIDATE] Duel Arena: you struck and weren't struck this round (to you)
		RoundLose = { id = "rbxassetid://5188022160", volume = 0.25 }, -- [CANDIDATE] Duel Arena: you were struck and didn't strike (to you)
		-- the other mini-games
		TileWarn = { id = "rbxassetid://158050602", volume = 0.12, range = 50 }, -- [CANDIDATE] Falling Tiles: a tile starts to flash (in the world)
		TileDrop = { id = "rbxassetid://9126259915", volume = 0.15, range = 60 }, -- [CANDIDATE] Falling Tiles: a tile drops (in the world)
		Orb = { id = "rbxassetid://2848703459", volume = 0.25 }, -- [CANDIDATE] Orb Rush: you grabbed an orb
		GoldOrb = { id = "rbxassetid://76932672222714", volume = 0.3 }, -- [CANDIDATE] Orb Rush: you grabbed a gold orb (worth 3)
		GateOpen = { id = "rbxassetid://212719873", volume = 0.3 }, -- [CANDIDATE] Obby of Knowledge: your gate opens
		Finish = { id = "rbxassetid://82897079787083", volume = 0.35 }, -- [CANDIDATE] Obby of Knowledge: someone reached the finish (to everyone)
		-- the tycoon: a quiet loop at the building site while a stage is under construction (only heard close
		-- to it), and a short sound where it stands when it's finished (the owner hears it anywhere)
		Building = { id = "", volume = 0.12, range = 70 }, -- [SILENT] a LOOPABLE soft construction sound (tapping, sawing)
		BuildDone = { id = "rbxassetid://158050602", volume = 0.35, range = 120 }, -- [CANDIDATE] a short "done" chime
		-- the push glove (Push Off, Falling Tiles, Duel Arena): heard in the world near the players
		Push = { id = "", volume = 0.2, range = 60 }, -- [SILENT] a push: a short soft whoosh or "hup"
		PushHit = { id = "", volume = 0.22, range = 60 }, -- [SILENT] the push lands on someone: a soft bump
		PushChain = { id = "", volume = 0.18, range = 60 }, -- [SILENT] a pushed player bumps into another: a lighter bump
		PushFloat = { id = "", volume = 0.2, range = 60 }, -- [SILENT] the funny one: a player sits in the air (a "boing" / float)
		RingDrop = { id = "", volume = 0.2, range = 90 }, -- [SILENT] Push Off: the outer ring of the platform drops
		RingOut = { id = "", volume = 0.25 }, -- [SILENT] Duel Arena: you were pushed off the ring (to you)
		-- question rounds and tutor events (to you)
		MistakeBack = { id = "", volume = 0.2 }, -- [SILENT] a question you got wrong before comes back
		LiveQuiz = { id = "", volume = 0.3 }, -- [SILENT] the tutor's live quiz starts in the hub (to everyone in it)
		DoubleXp = { id = "", volume = 0.3 }, -- [SILENT] exam week double XP switches on (to everyone)
	} :: { [string]: SoundEntry },

	-- pets saying something now and then: OFF by default (PetsEnabled), and rare when on
	PetsEnabled = false,
	PetEvery = { 45, 90 }, -- seconds between one pet's sounds, at random
	PetHear = 40,
	Pets = {
		bookworm = { id = "", volume = 0.2 }, -- [SILENT]
		owl = { id = "", volume = 0.2 }, -- [SILENT]
		robocat = { id = "", volume = 0.2 }, -- [SILENT]
		phoenix = { id = "", volume = 0.2 }, -- [SILENT]
		dragon = { id = "", volume = 0.2 }, -- [SILENT]
	} :: { [string]: SoundEntry },

	-- one calm set for every theme: a button click, and a menu opening (closing plays it softer)
	Click = { id = "rbxassetid://113397864512278", volume = 0.25 } :: SoundEntry, -- [CANDIDATE] a short soft UI click
	MenuOpen = { id = "rbxassetid://140910216", volume = 0.2 } :: SoundEntry, -- [CANDIDATE] optional: "" = menus open quietly
	-- optional: a theme's own click instead (keys: bloxy, gamer, retro, midnight, ocean, forest, sunset, grape,
	-- mono; "My website theme" uses bloxy / gamer / retro). Keep them as soft as Click. Empty = Click for all.
	ClickByTheme = {} :: { [string]: SoundEntry },
}

return Config
