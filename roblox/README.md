# Bloxy's Academy: the Roblox game

All the game's code, in Luau, set up for [Rojo](https://rojo.space) so it syncs into Roblox Studio in one go.
Everything is built by code: the hub, the 8 school plots, all 26 tycoon models, the mini-game arenas and the
screens. No Toolbox models, nothing to place by hand. Studio is only for syncing, testing and publishing.

What's in it:

- **Phase 4, account linking**: the student types the 6-character code from their profile (10 minutes, single use).
- **Phase 5, tycoon**: a school campus in 7 stages, 26 upgrades, 8,690 coins in total, with build timers and week-gates.
  A Level (A2) students get the fast track: 3,475 coins in total, gates 3.5x shorter.
- **Phase 7, mini-games**: Falling Tiles and Orb Rush, each playable as 1v1, Team or Free-for-all, with a 5-token entry
  and the daily token caps.
- **Phase 6, boosts**: finished tycoon stages and pets raise the XP and coins earned on the website (up to 2.75x XP,
  1.5x coins). Five pets, bought with coins, follow you around. The website applies the boost, then its caps.
- **Phase 8, revision speed-ups**: while a build runs, "Revise: build faster" in the Build menu asks O/AS/A Level
  revision questions (the tutor's own first). Each right answer takes 10% off that build, at most half.
- **Phase 9**: level tracks (AS one-year milestone, A Level fast track hidden from the boards), all-time and weekly
  leaderboards in the hub, a monthly vote for a title or trail, tycoon completion rewards with the permanent
  Academy Architect title, the Quiz Battle mini-game, and sprinting. Walk-in buildings each have an interaction spot for
  later (see `docs/FUTURE-IDEAS.md`). Then: sit on chairs, ride your pet (R), 2v1 in Team mode, choose your
  mini-game, a question round before every game that hands out gear tiers, and two new games: Obby of Knowledge
  and Duel Arena. Since website API v6 the boards, notes, milestones, quiz answers and duel results all talk to the
  real website.
- **Round 8**: a night sky with stars and an aurora, the push glove and a new game, Push Off (the glove is in Falling
  Tiles and Duel Arena too), mistakes that come back a few days later until they're right, and the tutor's events
  (exam week double XP, a live quiz in the hub).

![Full campus](docs/preview-campus.jpg)
![Courtyard close-up](docs/preview-courtyard.jpg)
![Hub plaza](docs/preview-hub.jpg)

(Previews rendered outside Roblox from the same builder code. In Studio the lighting is darker and bluer, and the
arched windows and the observatory slot are cut out with CSG.)

---

## Studio steps for Fun

### One-time setup (about 15 minutes)

1. **Install Rojo**
   - On your PC: download `rojo-7.4.4-windows-x86_64.zip` from github.com/rojo-rbx/rojo/releases and unzip
     `rojo.exe` into this `roblox` folder (Git ignores it). If you use Rokit instead, `rokit install` here reads `rokit.toml`.
   - The Studio plugin: with Studio closed, run `rojo plugin install` in this folder once.
2. **Make the place**: Studio > New > **Baseplate**. Save it anywhere (e.g. `BloxysAcademy.rbxl`).
   The game deletes the template's Baseplate on start and builds its own world.
3. **Publish it once** (File > Publish to Roblox, as a new experience). DataStores (saving schools) only work in a
   published place.
4. **Game Settings > Security**: turn on **Allow HTTP Requests** and **Enable Studio Access to API Services**. Save.

### Every time the code changes

1. Open a terminal in this `roblox` folder and run: `rojo serve` (leave it running).
2. In Studio: Plugins > Rojo > **Connect**. Everything syncs into ReplicatedStorage/Shared,
   ServerScriptService/Server and StarterPlayerScripts/Client.
3. Test (below), then File > **Publish to Roblox**. Live servers pick it up as they restart
   (or Creator Hub > your experience > Servers > Shut down all servers to update at once).

No terminal? `rojo build default.project.json -o BloxysAcademy.rbxlx` makes a place file you can open instead,
but then the API settings below have to be added again each time, so `rojo serve` is easier.

### Testing before the website API is live (test mode)

With no API key set, **Play in Studio** uses a fake website (`src/server/Services/MockBackend.luau`) and the screen
shows a yellow **TEST MODE** badge. It never runs in the published game.

- Link codes: `ABC234` = O Level student, `ASYEAR` = AS student past the 365-day milestone, `ASSOON` = AS student
  200 days in (the milestone answers `not_yet`), `FAST22` = A Level student (fast track: 40% prices, gates / 3.5, off
  the boards). Each has one of the website's themes (Bloxy, Retro, Bloxy dark, Dark Gamer).
- Test students start with 9,000 coins, 60 tokens and 400 days enrolled, so every stage is open
  (change `START` at the top of MockBackend to try the week-gates).
- **Build all** on the TEST MODE badge finishes every stage at once, to see the whole school. The server refuses it
  outside test mode, and a school built this way is never saved.
- Mini-games need 2+ players: Test tab > Clients and Servers > **2 players** (1v1) or **4 players** (Team), Start.
  Each test window links with its own code.
- **Tutor events** in test mode: while playing, switch the Studio view to **Server** (Test tab > Current: Server),
  select **Workspace** and add boolean attributes in Properties (Attributes > +):
  `TestDoubleXp`: tick it = exam week double XP (the banner shows, and the fake website's `quiz_answers` /
  `duel_result` answer with doubled XP, like the real one). `TestLiveQuiz`: tick it = the tutor pressing
  **Start live quiz**; the quiz starts 10 seconds after the game sees it. Untick and tick again for another one.
  The game checks every `Config.Events.PollSeconds` (20), so allow up to 20 seconds after ticking.
- **Mistakes come back** are 3 days later, so to try it set `Config.Mistakes.ReturnAfterDays = 0` for the test
  (then a wrong answer comes back in the very next question round), and set it back after.

### Connecting to the website (when the API is deployed)

The game needs the site address and the same secret as `ROBLOX_GAME_KEY` in Vercel. Two ways; use the first for
the published game:

1. **Roblox Secrets** (best: the key never sits in the place file).
   Creator Hub > your experience > Secrets > Add:
   - `bloxy_api_key`: value = the game key, domain = your site's domain (e.g. `yoursite.vercel.app`).
   - `bloxy_api_url`: value = `https://yoursite.vercel.app` (no path: the game adds `/api/game`), same domain.
2. **ServerStorage attributes** (easy for Studio testing). In the Explorer: ServerStorage > Insert Object >
   **Configuration**, name it `ApiSettings`, then in Properties > Attributes add two **string** attributes:
   `ApiUrl` = `https://yoursite.vercel.app` and `ApiKey` = the game key. ServerStorage is never sent to players,
   but anyone who can edit the place can read it, so don't make the place copyable.

Once either is set, the TEST MODE badge disappears and linking uses real codes from the website.

### If something looks wrong

- View > **Output** shows `[Api]`, `[Store]`, `[Tycoon]` and `[MiniGames]` messages.
- "Couldn't load your school": API Services aren't enabled (step 4) or Roblox DataStores are down.
- Mini-games always "for fun": the player isn't linked, has fewer than 5 tokens, hit a cap, or DataStores can't be read
  (the game then treats everyone as capped, on purpose).

---

## Economy rules (all numbers in `src/shared/Config.luau` and `src/shared/TycoonCatalog.luau`)

Coins and tokens live **only on the website**. The game never stores, invents or edits them; every change is an API
call with a request id, so a retry or double click is charged once. Tokens are never sold and nothing gives Robux:
the game has no MarketplaceService code at all. No site name or link is shown in-game ("the study site").

### Tycoon (Phase 5)

| Stage | Opens after (normal / fast track) | Coins (normal / fast) | Upgrades |
|---|---|---|---|
| 1 Groundworks | day 0 / day 0 | 300 / 120 | Front Path, Study Desk, Lamp Posts, Notice Board |
| 2 Classroom | 2 weeks / 4 days | 700 / 280 | Floor, Walls, Roof, Smart Board |
| 3 Library | 5 weeks / 10 days | 1,100 / 440 | Library Hall, Bookshelves, Reading Tables, Giant Globe |
| 4 Science Lab | 9 weeks / 18 days | 1,500 / 600 | Lab Building, Lab Benches, Specimen Tanks, Greenhouse |
| 5 Computer Lab | 14 weeks / 28 days | 1,600 / 640 | Tech Block, Computer Desks, Server Racks, Roof Antenna |
| 6 Great Hall | 20 weeks / 40 days | 1,790 / 715 | Great Hall, Fountain, Garden, House Banners |
| 7 Towers | 28 weeks / 56 days | 1,700 / 680 | Clock Tower, Observatory |
| **Total** | | **8,690 / 3,475** | 26 |

- A stage opens when the student has been enrolled long enough **and** the stage before is finished.
- Build timers: 1 minute (path) up to 3 days (Clock Tower, Observatory); every upgrade of 400+ coins takes 1-3 days.
  One build at a time (`MaxConcurrentBuilds`).
- Fast track = website tier `A` (A Level, A2). Prices x0.4 (rounded to 5), gates / 3.5, timers unchanged
  (`FastTrack.TimerScale` to change that).
- Each upgrade is charged once ever (request id `ty-<robloxId>-<upgradeId>`), so a crash between paying and saving
  never charges twice: building it again is free.

### Mini-games (Phase 7)

The website decides and pays (API v2 `minigame_start` / `minigame_finish` / `minigame_cancel`); the game only says
who played and who won. `src/shared/MiniGameRules.luau` mirrors the rules for the Studio test mode and the tests.

- Entry 5 tokens from every player who can still win something; the entries make the pot.
- One side wins: the whole winning team, or the one winner of a 1v1 / free-for-all (a tie for first is a draw).
  The winners who paid share the pot. A draw gives every entry back.
- Most a player can win **in one game: 1v1 10, Team 15, Free-for-all 20**, and **30 a day** in total, but always at
  least their own entry back. What's over a cap is gone, so mini-games never create tokens.
- After **3 games in a day against every opponent in a game**, it's just for fun for that player.
- Unlinked, fewer than 5 tokens or under one entry left today = plays for fun (no entry, no prize).
- Mini-game winnings are **never boosted** (`Boosts.getMultiplier(_, "minigame")` always returns 1, and the mini-game
  code doesn't call Boosts at all).
- A crashed game or a server shutting down mid-match cancels the match (every entry back); a match that is never
  finished is refunded by the website after 2 hours. If the website can't be reached at the start, it's for fun.
- **Team mode starts with 3 players (2v1)**; 5 and 7 players give 3v2 and 4v3. The smaller side is evened out in the
  game (`MiniGameRules.handicap` / `extraLives`, tested): Falling Tiles gives it as many extra lives as it is short of
  players (2v1: the solo player 1), Orb Rush counts its orbs for more (2v1: 2x), Quiz Battle gives it more health
  (2v1: 2x). Quiz Battle's team result compares the share of each team still standing. The website already accepts
  uneven teams (it only needs two sides); the winners share the pot as before.

### Boosts (Phase 6)

Numbers in `Config.Boosts` and `src/shared/PetCatalog.luau`; maths in `src/shared/BoostRules.luau` (tested).

| Stages built | 0 | 1 | 2 (~wk 2) | 3 (~wk 6) | 4 (~wk 12) | 5 (~wk 20) | 6 (~wk 30) | 7 (complete) |
|---|---|---|---|---|---|---|---|---|
| XP | 1.00x | 1.05x | 1.25x | 1.50x | 1.75x | 2.00x | 2.25x | 2.50x |
| Coins (a quarter of the XP bonus) | 1.00x | 1.01x | 1.06x | 1.13x | 1.19x | 1.25x | 1.31x | 1.38x |

Pets (best one owned counts, they don't stack): Bookworm 100 coins +0.05, Study Owl 250 +0.10, Robo-Cat 500 +0.20,
Phoenix 900 +0.35, Scholar Dragon 1,500 +0.50. Ceiling: 2.75x XP (pets included), 1.5x coins in total.

How it works: the game server sends the website the number of stages built and the best pet (`Api.setBoost`, on join,
when a stage finishes and when a pet is bought). The website works the multipliers out again itself and applies them in
`award_xp` to study rewards, **before** its caps (`supabase/migrations/0041_game_boosts.sql` and `0042_game_spend_convert.sql`
on the website branch, which sets the 2.75x ceiling as economy rule `game_boost_xp_max`; run by hand).
Mini-game prizes, conversions and tokens are never boosted. Pets are bought like upgrades (`pet-<userId>-<petId>`
request id, so each is charged once ever) and are saved in the `Pets_v1` DataStore. Pet models: `Builders/Pets/`.

### Book of Knowledge and Comeback (hub)
An open book floats above the spawn with the light of knowledge over it (`buildBook` in `src/server/World/Hub.luau`).
Each player's screen bobs and turns it (`src/client/Float.luau`) and flips its pages (`src/client/BookPages.luau`):
slowly while you stand within 30 studs, quickly when you touch the light (prompt or click), stopping on a page with
a random motivational message. Edit the messages, the doodles shown on flipping pages, the page count and the cooldown
in `src/shared/Motivation.luau`. One message per player every 8 seconds; it gives no coins or tokens.
- Notes on the flipping pages: the student's own and their tutor's notes from the website (`notes`, API v6; test
  mode uses fake ones). Notes are typed by people, so each topic and text goes through Roblox's text filter
  (`TextService:FilterStringAsync`, `GetNonChatStringForUserAsync`) for that player first; a note the filter can't
  check is left out, and a note without a topic shows just its text. No notes: the pages show the doodles.
- If the page writing shows upside down, set `PAGE_TEXT_ROTATION` to -90 in `Hub.luau`.

### Day and night
One day takes `Config.DayNight.CycleMinutes` (20) minutes, the same moment for everyone (`src/shared/DayCycle.luau`,
`src/client/DayNight.luau`). Lamps (`Kit.lamp`) are off by day and glow at night; other lights dim to 30% by day; the
book's light stays on by day at 45% and is brightest at night.

At night the sky gets stars (the Sky's own, `Config.DayNight.Stars` at full night, fading in from dusk; the hub's
haze thins so they show) and a slow aurora: three glowing ribbons in the north (green, blue and violet,
`AuroraColors`), each two Beams, swaying slowly and breathing in brightness, kept round the camera like the sky.
Light on performance: 6 Beams, moved 10 times a second, switched off by day. `Aurora = false` turns it off.

### Buying and mini-game locks
- Every purchase (tycoon stages, pets, token conversions) asks first in a box that names the item and the price.
  Its Confirm button unlocks after 2.5 seconds (a bar fills across it); Cancel works at once.
- There are no refunds. Coins live on the website, which has no refund action, and the confirm box covers accidental
  clicks. Mini-game entries come back automatically when a match is cancelled or drawn.
- During a mini-game the menu buttons are hidden, open panels close, and the server refuses menu actions
  (`Net.LockedInMatch`) until the game ends.

### GUI theme

- Menu > **Theme**: "My website theme" (default) follows the theme picked on the study site; or the website's own
  Bloxy, Dark Gamer and Retro; or the game's Midnight, Ocean, Forest, Sunset, Grape, Mono. The choice is saved per
  player (`Settings_v1` DataStore). Only looks.
- **Light or dark** follows the student's mode on the website. The website sends its theme's colours for that mode
  in `profile.theme = { name, background, surface, accent, text }` (`"#RRGGBB"`, or `null`); every other choice has
  a light and a dark version (`Theme.Presets` / `Theme.LightPresets`; Dark Gamer is always dark, as on the website).
  Text, panels and buttons all take the theme's colours, and gold / green / red / purple text is shown darker on
  light themes so it stays readable (`Theme.textTone`). Tested: text contrasts with panels in every theme and mode.
- How the GUI is re-coloured: each element remembers which palette colour it was given (attributes `TK_<property>`),
  so a theme change recolours it by what it is, even when two theme colours are the same (white panels in a light
  theme). Elements marked `NoTheme` (the colour swatches, button shine) are left alone.
- [!] The website keeps light/dark in a browser cookie and saves it to the profile only when the student switches it
  on the profile page (since the v6 update). If the game shows light while the site is dark, switch light/dark once
  on the profile page and the game follows on its next profile refresh (within 90 seconds).

### Sound
Every sound ID is in **`Config.Sounds`** (`src/shared/Config.luau`) with its volume; swap them there.
`src/shared/SoundKit.luau` plays them (rules tested), `src/client/Audio.luau` does the listening side. The aim is a
calm, normal Roblox feel: soft clicks, quiet gains, no pitch tricks, nothing that repeats fast.
- **Music** follows the day and night cycle: `Music.Day` (one calm track) by day, `Music.Night` (softer, quieter)
  once it is more than half dark (`NightFrom`), `Music.MiniGame` during a match; slow cross-fades (`FadeSeconds`).
  `Music.Intro` (set: `rbxassetid://128100561912476`, 1:52.86) plays through the first-join cinematic and tutorial
  (looped, a little quieter in the tutorial), with the background music hushed until the tutorial ends (see First join).
- **Footsteps**: Roblox's own (they speed up when you sprint), on the Effects volume. `Effects.Step` / `SprintStep`
  replace them only if you give them an id. Riding a pet keeps Roblox's footsteps unless `PetStep` has an id.
- **Pets** are off (`PetsEnabled = false`); turned on, a pet makes its sound only every 45-90 seconds.
- **Money**: `Buy` when a purchase goes through (sent by the server), `Coins` / `Tokens` when they go up; never on
  spending. `Victory` / `Defeat` at the end of a mini-game with other players.
- **Hits**: `Hit` (Roblox's own soft landing sound, quiet) at the one hit, a touch lower and louder for big hits.
- **Battles**: `Shot` when a Duel Arena strike flies (the book bolt), `Swing` for each Quiz Battle swing (both
  Roblox's own soft jump whoosh for now; a soft laser fits `Shot`), heard near the fighters. `RoundWin` /
  `RoundLose` to each duellist after a round (struck without being struck / the other way round; both or neither:
  nothing).
- **Every match**: `Countdown` on each "3, 2, 1" and `Go` at the start (to everyone in it), `Correct` / `Wrong` for
  each answer (question rounds, duel rounds, obby gates), `Knockout` when you're out.
- **Mini-games**: Falling Tiles `TileWarn` / `TileDrop` (one per batch of tiles, in the world, soft), Orb Rush `Orb`
  / `GoldOrb` (to the one who grabbed it), Obby `GateOpen` (to you) and `Finish` (to everyone).
- **Push glove** (new, all `[SILENT]` until you pick them): `Push` when someone pushes, `PushHit` when it lands,
  `PushChain` when a pushed player bumps another, `PushFloat` for the funny float, `RingDrop` when a Push Off ring
  falls, `RingOut` (to you) when you're pushed off the Duel Arena ring.
- **Mistakes and tutor events** (new, `[SILENT]`): `MistakeBack` when a question you got wrong comes back,
  `LiveQuiz` when the tutor's live quiz starts, `DoubleXp` when exam week double XP switches on.
- **Building**: `Building` loops quietly at a building site while a stage is under construction, heard only close
  to it (`range` 70), and stops when it's finished; then `BuildDone` plays where it stands, and for the owner
  wherever they are if they're away from it.
- **Clicks**: one calm `Click` for every button and `MenuOpen` when a menu opens (closing plays it softer). A theme
  can have its own soft click in `ClickByTheme` (keys bloxy, gamer, retro, midnight, ...); empty = `Click` for all.
- **Volume**: Menu > Theme has Music and Effects (0-100%, steps of 10), saved per player. Every sound plays through
  the `Music` or `Effects` SoundGroup, and each player's client sets its own copy, so it also covers server sounds.
- Tags in Config: `[ROBLOX]` = a sound file inside every Roblox client, works as it is. `[CANDIDATE]` = an id
  picked from the Creator Store, not yet heard in game (test list below). `[SILENT]` = `""`, plays nothing until
  you paste an id. Silent now: `Building` (until a seamless soft workshop loop is found), all pets (off anyway),
  Step / SprintStep / PetStep (Roblox's own footsteps play), and the nine new slots above (Push, PushHit, PushChain,
  PushFloat, RingDrop, RingOut, MistakeBack, LiveQuiz, DoubleXp). Built-in: Hit (landing thud), Shot and Swing (jump
  whoosh). Uploaded: Music.Intro.
- A sound whose id fails to load (deleted, private, moderated, not allowed in this experience) fails quietly:
  Roblox prints one "Failed to load sound" line in Output, that sound stays silent, and everything else carries on.
  To swap one, paste another `"rbxassetid://<id>"` into its `id` (volume stays) or set it to `""` to silence it.

#### Sound IDs to test in Studio (all `[CANDIDATE]`)
Play Solo with Output open. For each: you hear it at the moment named, it isn't loud next to the music, it fits,
and Output has no "Failed to load sound" line for its id. Tick it off, or swap the id.

| Slot | Id | When to hear it |
| --- | --- | --- |
| `Music.Day` | 9043887091 | in the hub by day |
| `Music.Night` | 123133493743759 | in the hub at night (or set `Lighting.ClockTime` to 0) |
| `Music.MiniGame` | 9042113917 | during a match |
| `Click` | 113397864512278 | any button |
| `MenuOpen` | 140910216 | opening a menu (closing plays it softer) |
| `Effects.Buy` | 5245661723 | buying a tycoon stage or a pet |
| `Effects.Coins` | 6787582810 | coins going up (a match reward, collecting) |
| `Effects.Tokens` | 330274138 | tokens going up |
| `Effects.Countdown` | 137478153 | each "3, 2, 1" before a game |
| `Effects.Go` | 76932672222714 | the game starts |
| `Effects.Correct` | 158050602 | a right answer (question round, duel, obby gate) |
| `Effects.Wrong` | 18435662576 | a wrong answer |
| `Effects.Knockout` | 127539968829015 | being knocked out / falling off |
| `Effects.Victory` | 82897079787083 | winning a match (with someone else in it) |
| `Effects.Defeat` | 5188022160 | not winning a match |
| `Effects.RoundWin` | 82897079787083 | Duel Arena: you struck, they didn't |
| `Effects.RoundLose` | 5188022160 | Duel Arena: they struck, you didn't |
| `Effects.TileWarn` | 158050602 | Falling Tiles: a tile starts flashing |
| `Effects.TileDrop` | 9126259915 | Falling Tiles: a tile drops |
| `Effects.Orb` | 2848703459 | Orb Rush: grabbing an orb |
| `Effects.GoldOrb` | 76932672222714 | Orb Rush: grabbing a gold orb |
| `Effects.GateOpen` | 212719873 | Obby: your gate opens |
| `Effects.Finish` | 82897079787083 | Obby: someone reaches the finish |
| `Effects.BuildDone` | 158050602 | a tycoon stage finishes (TEST MODE "finish all" doesn't play it: wait for a short build) |

Some ids are shared between slots (Victory = RoundWin = Finish, Defeat = RoundLose, Correct = TileWarn = BuildDone,
Go = GoldOrb). That's fine; give a slot its own id later if two moments should sound different.
- Each entry can also have `range` (studs it is heard from in the world, default 90).

#### Audio to upload (free, licence-clear)
(Most slots now hold `[CANDIDATE]` ids, see "Sound IDs to test" above; this table is for replacing one that fails
or doesn't fit, and for `Building`.)
Roblox only plays audio uploaded to Roblox. Either pick from Studio's Toolbox > Audio (filter "Creator: Roblox";
Roblox's own uploads and its licensed music library are free to use in experiences), or upload these CC0 files
(Creator Dashboard > Creations > Audio > Upload, mp3/ogg, under 7 minutes). Open each page and check the licence
still says CC0 before you upload. Then paste `"rbxassetid://<number>"` into the `id` of the entry named.

| Config.Sounds entry | Suggested file | Source | Licence |
| --- | --- | --- | --- |
| `Music.Day` | "Town Theme RPG" (cynicmusic), or a track from "JRPG Pack 4 Calm" | opengameart.org/content/town-theme-rpg, opengameart.org/content/jrpg-pack-4-calm | CC0 |
| `Music.Night` | "Ambient Relaxing Loop" (isaiah658), or "calm track" | opengameart.org/content/ambient-relaxing-loop, opengameart.org/content/calm-track | CC0 |
| `Music.MiniGame` | a livelier loop from "JRPG Pack 4 Calm" (SubspaceAudio) | opengameart.org/content/jrpg-pack-4-calm | CC0 |
| `Music.Intro` | already set (`rbxassetid://128100561912476`) | | |
| `Click` | Kenney "Interface Sounds": a soft click (e.g. click_001) | kenney.nl/assets/interface-sounds | CC0 |
| `MenuOpen` | Kenney "Interface Sounds": a soft open / switch sound | kenney.nl/assets/interface-sounds | CC0 |
| `Effects.Coins` | one soft coin from "12 Coin Sound Effects" (StarNinjas) | opengameart.org/node/123368 | CC0 |
| `Effects.Tokens` | a different, brighter coin from the same pack | opengameart.org/node/123368 | CC0 |
| `Effects.Buy` | Kenney "50 RPG sound effects": a coin-bag / cloth sound | opengameart.org/content/50-rpg-sound-effects | CC0 |
| `Effects.Victory` / `Defeat` | Kenney "UI Audio" or "Interface Sounds": a short rising / falling tone | kenney.nl/assets/ui-audio | CC0 |
| `Effects.Countdown` / `Go` | Kenney "Interface Sounds": a soft tick, and a short bright confirmation | kenney.nl/assets/interface-sounds | CC0 |
| `Effects.Correct` / `Wrong` | Kenney "Interface Sounds": a soft confirmation, and a soft low "error" (not a buzzer) | kenney.nl/assets/interface-sounds | CC0 |
| `Effects.Knockout` | Kenney "Digital Audio": a short falling tone | kenney.nl/assets/digital-audio | CC0 |
| `Effects.Shot` | Kenney "Sci-fi Sounds": a small, soft laser (one of the laserSmall files) | kenney.nl/assets/sci-fi-sounds | CC0 |
| `Effects.Swing` | Kenney "RPG Audio": a light swish / cloth sound (or keep the whoosh) | kenney.nl/assets/rpg-audio | CC0 |
| `Effects.RoundWin` / `RoundLose` | Kenney "Digital Audio": a short rising / falling pair | kenney.nl/assets/digital-audio | CC0 |
| `Effects.TileWarn` / `TileDrop` | Kenney "Impact Sounds": a light tap, and a soft low thud | kenney.nl/assets/impact-sounds | CC0 |
| `Effects.Orb` / `GoldOrb` | two pickups from "12 Coin Sound Effects" (not the ones used for Coins / Tokens), or Kenney "Digital Audio" | opengameart.org/node/123368 | CC0 |
| `Effects.GateOpen` / `Finish` | Kenney "Interface Sounds": an "open" sound; Kenney "Music Jingles": a short jingle | kenney.nl/assets/interface-sounds, kenney.nl/assets/music-jingles | CC0 |
| `Effects.Building` | a seamless 2-4 s loop of soft wood taps / sawing, e.g. made from Kenney "Impact Sounds" (wood) | kenney.nl/assets/impact-sounds | CC0 |
| `Effects.BuildDone` | Kenney "Music Jingles": one short, calm jingle | kenney.nl/assets/music-jingles | CC0 |

### First join: cinematic and tutorial
- Once per player (saved in the `Settings_v1` DataStore as `intro`; skipping counts as seen). Skip any time (during
  the cinematic it skips the tutorial too).
- **A fixed timeline written for the 1:52.86 intro track** (`Config.Cinematic`, `Shared/CinematicTiming.luau`,
  tested), driven every frame from the track's own position so buffering can't put it out of step. The camera
  never holds still:
  - 0-3 bars in, fade up from black; 3-12 wide aerial, drifting round the academy
  - 12-31 fly-past of what the tutorial explains: a glide down onto the player's own plot (plot 1 as a sample if
    they have none), a tracking shot along the arena row in the sky, round the 1v1 pad
  - 31-34 on toward the plaza, speeding up; 34-42 swoop onto the plaza
  - 42 (the strong cue) the gold "Welcome to Bloxy's Academy" pops: scale-up, glow, a soft flash;
    43.5 "The comeback starts now"; 44-68 a slow orbit of the plaza under the titles (they fade 62-68)
  - 68-81 the rest of the plaza: round the Book of Knowledge and Comeback, past the Link / Build / Convert kiosks,
    past the three match pads; 81-84 pull back
  - 84 (the soft outro) "Your story starts here..." typed, while the camera cranes up and away
  - 100-106 the words fade, to black; 106-112.86 the bars open onto the tutorial's first shot (your plot)
  Each cut between fly-past spots hides in a quick dip to black. The server sends the spots (IntroLook "tour");
  the fly-pasts are `Config.Cinematic.Tours`, the rest of the path the `Camera` keys (angle, distance, height round
  the plaza). Missing spots hand their time to their neighbours; none at all leaves the `Camera` keys to run.
- The track keeps playing (looped, at `TutorialVolume`) through the tutorial, then fades (`FadeSeconds`) into the
  day/night music. If it doesn't load (no permission, moderation, offline), Output says `[Intro] The intro music
  didn't load: running the cinematic without it.` and the same timeline runs silently, `FallbackSpeed` times faster.
  A loaded track of another length gets a warning (the marks are fixed seconds).
- While the cinematic plays, the HUD and toasts, the chat (window, input bar, bubbles), player list, backpack and
  proximity prompts (the book's prompt sits over the spawn) are hidden. The chat comes back for the tutorial, the
  rest when it ends.
- Then the tutorial, one card each with a camera shot: your plot ("your first build is free but takes time"), how
  right answers cut build time, each mini-game with a look at its arena, the 1v1 pad, and "Ready?". Each card's
  Next unlocks after a beat, counting down (`Config.Cinematic.Unlock`: 10, 8, 7 per game, 8, 5 seconds).
- The arenas it shows are still copies far up in the sky (`World/ArenaGallery.luau`, nobody can reach them,
  always streamed in).
- **The first tycoon build is free** (`Config.Tycoon.FirstBuildFree`): only a student's very first build, decided
  by the server, nothing sent to the website, saved with the school (`freeUsed`) so it can't be used twice. It still
  takes its full build time. The Build menu shows "FREE".
- In Studio without a published place the DataStore is memory only, so the intro plays each test session.
  Players who already had settings saved before this update see it once too (they can skip).

### Player card and the owner look
- The card (top left) shows name, coins, tokens, **level and prestige** (from the website profile) and the boost.
- **Owner (FunnyBlox)**: like the website's owner exclusives, a shining gold name, a gold OWNER pill with a turning
  rainbow edge, the owner crown (built from Parts, `Builders/Owner/Crown.luau`) and a gold [OWNER] before chat
  messages. Only the server decides who is the owner (`Owner.check`, tested): the website's tutor account once
  linked, the user account the place is published on, or a UserId in `Config.Owner.UserIds`. Nobody can buy, win
  or equip it. Studio test players (Player1, Player2) never get it.

### Revision speed-ups (Phase 8)

- Build menu > **Revise: build faster** (shown while a build runs and it can still be cut): 3 questions at a time.
- The server fetches them (`speedup_questions`) and keeps the right answers; players only see prompts and options,
  and after answering, the right option and the tutor's explanation.
- Each answer goes to the website (`speedup`, build id = the purchase id `ty-<robloxId>-<upgradeId>`), which checks
  it and answers with the build's **total** cut: 10% of the build's time per right answer, never more than half.
  `TycoonRules.setCut` applies it (tested); on join the game re-reads the cut, so it carries across servers.
- No XP, coins or tokens from these: the reward is the shorter timer. Wrong bank answers go to the student's
  Fix my mistakes deck on the website. Code: `Services/SpeedupService.luau`, `client/UI/SpeedupPanel.luau`.

### Level tracks (Phase 9)
`src/shared/Tracks.luau`, from the website's `tier`:
- **O Level**: the normal track, on the leaderboards.
- **AS Level**: the normal track, on the leaderboards, plus the **one-year milestone** at 365 days enrolled
  (`profile.track.as_year_at` is the date): the permanent title "AS Graduate" and the website's one-off reward
  (`milestone` `as_one_year`). Before the date the website answers `not_yet` (asked again on a later visit); a
  `not_eligible` answer (not on AS, or a tutor) is saved and never asked again. If the website's daily job gives it
  first, `profile.milestones` lists it and the game's title follows without asking.
- **A Level (A2)**: the fast track. Prices are `profile.track.cost_percent` % of normal (40) and week-gates are divided
  by `track.gate_divisor` (3.5), read from the website (`TycoonRules.pricing`; `Config.Tycoon.FastTrack` is only the
  fallback for an answer without a track). The website leaves them off the leaderboards (`track.on_leaderboards`).

### Leaderboards
Two boards in the hub plaza: **All-time XP** and **This week** (top 10, re-read every minute; `src/shared/Boards.luau`,
`Services/LeaderboardService.luau`), read from the website's `leaderboard` action (`alltime` / `weekly`), the one
board the game and the website share. All-time is every XP ever earned (`profile.alltime_xp`; `profile.xp` is only
the XP towards the level); weekly is XP since Monday 00:00 Mauritius time (Sunday 20:00 UTC, `resets_at`), before
multipliers. The game keeps no boards of its own (the old OrderedDataStores are no longer used). Rows carry no names:
each shows its Roblox name (`Players:GetNameFromUserIdAsync`, cached an hour), or "Student" for someone who hasn't
linked the game. A student's website name (`profile.name`) is only ever shown to that student (their HUD and the
welcome line), never on a board or over a head. Test mode shows five made-up rows plus the linked test student.

### Tycoon completion and milestones
Finishing every stage gives the **Academy Architect** title and the **Academy Architect trail** for good (saved in
the `Awards` DataStore, apart from the school; the saved ids are still `headmaster` / `headmaster_trail`), confetti,
and the website's one-off reward (`milestone` `tycoon_complete`: 250 XP + 50 coins and its own title and cosmetics on
the website; retried each visit until the website confirms). The reward toast shows only the first time
(`duplicate` false). The 2.5x completion boost (Phase 6)
still applies on top.

### Monthly vote and titles
Menu > **Awards**: vote once a month (linked students) for one of three items (titles or trails,
`src/shared/VoteCatalog.luau` / `Titles.luau`; set a month's three items in `VoteCatalog.Ballots`, otherwise they
rotate). Next month anyone can claim the winner for free and keep it. Tie: the one listed first wins; no votes, no
winner. The same menu wears titles and trails: the title shows over your head for everyone, and the website title
is the default. Only looks: nothing to buy, no tokens, no Robux.

### Choosing a game, the question round and gear tiers
Players **choose the game and the mode** in the Games menu (the hub pads open it): one queue per game and mode, each
showing how many are waiting. Games: `src/shared/MiniGameCatalog.luau`.

**Before every game, a question round** (`MiniGameService.questionRound`): every player answers at the same time,
each from their **own** O/AS/A Level subjects (`speedup_questions`, the tutor's own first, then `questions`), or
general questions (`MiniGames/QuizFallback.luau`) if the website has none or is slow (`MiniGames/Questions.luau`:
general ones are ready at once, the website's replace them if it answers within 5 seconds). Every game asks
`Config.QuestionRound.Questions` (3) questions before the gear is given, 12 seconds each. Right answers stay on the
server.

The answers give each player a **gear tier** for that game (`MiniGameRules.tiers`, tested):
- **[3] overpowered**: the most right answers, then the least time (only one per match)
- **[2] a bit better**: more than half right (2 or 3 of 3), but not the top
- **[1] normal gear**: half or fewer right, or no answers in time

| Game | [1] normal | [2] better | [3] overpowered |
|---|---|---|---|
| Quiz Battle (fight) | Notebook: 100 health, 1x hits | Textbook: 125 health, 1.3x hits, a bit more reach and knockback | Golden Encyclopedia (glows): 175 health, 2x hits, 1.6x knockback, reach 11 |
| Falling Tiles | Trainers: speed 16, jump 7.2 | Spring Shoes: speed 19, jump 9.5 | Rocket Boots + Safety Net: speed 21, jump 12, catches one fall |
| Obby of Knowledge | Trainers | Spring Shoes: speed 18, jump 9 | Hall Pass + Rocket Boots: speed 20, jump 10, one gate free |
| Duel Arena | Notebook: 100 health, 1x strikes | Textbook: 125 health, 1.3x strikes | Golden Encyclopedia: 175 health, 2x strikes |
| Orb Rush | Bare hands | Orb Magnet: pulls orbs from 7 studs | Mega Magnet: pulls from 15 studs, orbs count 1.5x, speed 19 |
| Push Off (and the glove in Falling Tiles / Duel Arena) | Push Glove: 1x push, every 1.3s, reach 7 | Big Push Glove: 1.35x, every 1.1s, reach 8 | Mega Push Glove (gold, glows): 1.8x, every 0.9s, reach 9.5 |

All numbers are in `Config.Edges` (change freely). Gear is only an edge inside the game: the same 5-token entry,
payouts and caps, never extra tokens, coins or XP. Answers to the website's questions go to the website afterwards
(`quiz_answers` with `game` = `falling_tiles`, `orb_rush`, `quiz_battle`, `obby`, `push_off`, `duel_arena` or
`live_quiz`, at most 60 answers
a call: 5 XP a right one, wrong ones to the Mistakes page). The Output window says, for each
player, how many questions came from the website.

### Mistakes come back
A question you answer wrong in any question round (mini-game rounds, Duel Arena, Obby gates, the live quiz) comes back
in a later question round `Config.Mistakes.ReturnAfterDays` (3) days later, before your other questions, until you
get it right; wrong again = it comes back 3 days after that. The card says "BACK FROM A PAST MISTAKE" (and plays
`MistakeBack`). At most 2 come back in one round, and at most half of it; the 1v1
pad's subjects and chapters still apply. No answer in time isn't counted as a mistake. Kept per student in the
DataStore `Mistakes_v1` (at most 40, the oldest go first), whole questions included, so they come back even when the
website is slow; saved a few seconds after the last answer and when you leave. `MistakeService.luau`, rules
`Shared/MistakeRules.luau` (tested). This is the game's own list, next to the website's "Fix my mistakes" deck: the
website's questions still report their answers there as before.

### The push glove and Push Off
Click to push (`MiniGames/Push.luau`, all on the server; rules `Shared/PushRules.luau`, tested; numbers
`Config.Push`). A lunge, a small ring of air, and the nearest player in front within reach is pushed away. Its
strength follows the question round's tier (`Config.Edges.push`): tier 3 pushes 1.8x, tier 2 1.35x, tier 1 1x. The
glove is a boxing glove on the right hand (red; team colour in team games; gold and glowing for tier 3). In Push Off
and Falling Tiles it is put in your hand; in Duel Arena the answers are the main weapon, so the glove waits in the
hotbar (key 1) and a message says so.
- **Floats**: 15% of pushes make the target sit in the air for 1.2 seconds, then fall (not twice within 8 seconds).
- **Chains**: a pushed player who bumps into another pushes them too, with 60% of the force, at most 2 bumps deep.
- **Caps**: nothing ever moves faster than `MaxSpeed` (95); the force lasts 0.2 seconds, then it's just falling; a
  pushed player can't be pushed again for 0.9 seconds; team mates can't push each other (a chain bump can still hit
  anyone). The glove goes as soon as you're out, and nobody is left floating.
- **Push Off** (new game, all modes, `Builders/Arena/PushPlatform.luau`, `Config.PushOff`): a round platform of five
  rings like a target. After 30 seconds the outer ring flashes and drops, then one every 20 seconds, until only the
  gold middle is left. Pushed or fallen off = out (uneven teams: extra lives, as in Falling Tiles). Last one or team
  standing wins; at 140 seconds everyone still on shares it. The website gets `game` = `push_off`.
- **Falling Tiles**: everyone also has the glove.
- **Duel Arena**: both duellists can walk the ring and push while the questions run; pushed off the ring =
  `Config.Duel.RingOut` (15%) of your duel health, and back onto your podium.

### Tutor events: exam week double XP and the live quiz
The tutor switches them on in the website's Tutor HQ. Every game server asks the API's `events` action every
`Config.Events.PollSeconds` (20 seconds): `{ ok, events: { double_xp, live_quiz_at }, time }`. Missing, broken, or the
call failing (a website without it answers 400, or 503 `sql_update_needed` before its SQL update) = off, with no
warnings in the Output (`EventService.luau`, rules `Shared/EventRules.luau`, tested).
- **Exam week double XP**: a gold "EXAM WEEK: DOUBLE XP" pill at the top of every screen, a message when it switches
  on, and "(2x)" next to the XP boost on the card. **The website does all the doubling**: `quiz_answers`,
  `duel_result` and `result` already answer with the doubled XP, and study XP on the website doubles too. The game
  doubles nothing and shows the numbers exactly as the website gives them, so nothing is counted twice.
  **With the 2.75x cap**: the boost (tycoon stages + best pet) is capped at 2.75x, and exam week doubles on top of
  that on the website, so a student at the cap earns 5.5x; the website's daily game XP cap still applies. Mini-game
  token prizes are never boosted or doubled.
- **Live quiz**: `live_quiz_at` is the moment the tutor pressed Start live quiz; it stays set for 10 minutes (Stop
  clears it sooner). Each server runs one quiz per press: when it first sees a new time (within those 10 minutes),
  "LIVE QUIZ IN 0:10" shows on every screen, then everyone on the server who isn't in a match, a queue or on the
  1v1 pad gets 5 questions (15 seconds each), where they stand, each from their own subjects (mistakes due first).
  Joining a game is closed until it's over. After: the top three on the server (most right, then fastest) and your
  own score. Answers go to the website as `quiz_answers` with `game` = `live_quiz` (the website pays the XP, doubled
  in exam week). `Config.Events.LiveQuiz`, `LiveQuizService.luau`.

### Performance (what runs where)
- Pets follow their owners on each player's own screen (`client/PetFollow.luau`). The server only places a pet when
  it is taken out and re-places it if it drifts more than 40 studs from its owner (checked every 2 s), so nothing
  is sent over the network each frame. A ridden pet is welded to its rider and the client leaves it alone. Pets are
  `ModelStreamingMode = Persistent`.
- The Giant Globe spin and the blinking LEDs are tagged `Spin` / `Blink` by TycoonService and animated by each
  client (`client/Decor.luau`), only within 400 studs of the camera. The server copies stay still.
- State snapshots are sent only when something in them changed (the clock aside). The match status line and the
  queue counts ("waiting") are sent only when their text changes.
- Night lights further than 320 studs from the camera are switched off on that screen (checked once a second).
  Stars change in 8 steps instead of on every small change of the light. The aurora does nothing by day.
- The owner's shine/rainbow gradients are kept in lists (no tag lookup every frame); nothing runs without the owner.
- The push glove's per-frame check does nothing while nobody pushed is moving; glove clean-up runs 5 times a second.
- The tutor-events check (every 20 s) is skipped while the server is empty.

### Obby of Knowledge
A sky course (`Builders/Arena/ObbyCourse.luau`): stepping stones, beams with hurdles and rising stairs, with 4 gates.
Stand in front of a gate and a question comes up (the website's question bank for your subjects, general ones if it
has none): right = through the gate, wrong = 3 seconds, then another question. Fall off = back after your last gate.
First to the finish wins; at 180 seconds, the most gates (then who got there first). Teams: the higher average
progress, so 2v1 is fair. `Config.Obby`, ranking `MiniGameRules.raceRank` (tested).
Gear: [1] Trainers, [2] Spring Shoes (speed 18, jump 9), [3] Hall Pass + Rocket Boots (speed 20, jump 10, opens one
gate with no question).

### Duel Arena (1v1)
Two podiums facing each other (`Builders/Arena/DuelRing.luau`). 7 rounds; each round both get a question from their
own subjects at the same time. The first right answer strikes the other (a book flies across) for 30 x their gear's
hit power; a slower right answer strikes for half; wrong = no strike. A duel health bar shows over each head (nobody
really dies). Out of health = beaten; after round 7 the most health left (share of their maximum) wins, equal = a
draw. Gear is the fight gear: Notebook / Textbook / Golden Encyclopedia (health and hit power). The result goes to the
website's duel results (`duel_result`): a counted win pays 20 XP, a draw 10, a loss 0 (at most 5 counted duels a day,
3 against one opponent; the website decides). The right answers pay through `quiz_answers`, so nothing is paid twice. `Config.Duel`, strikes `MiniGameRules.duelStrikes` (tested).

**Heist Round** (Guards vs Robbers) isn't built: there's no Guards vs Robbers code in the repo or on any branch.
Add it under `roblox/` and it can become another game with the same question round.

### The 1v1 pad (Rivals-style) and question scopes
- In the plaza, between two plot roads: a round stage with two circles under a "1v1 DUEL" arch. Step on it and the
  Duel menu opens. Choose **all my subjects** (nothing ticked), **some subjects** (e.g. Computer Science + Business),
  **one subject**, or **chapters** (e.g. CS ch 12, or ch 1, 2, 5, 9; "All" = every CS chapter). Then
  **Find an opponent** and stay on the pad; the board over it shows who is waiting and for what.
- Matching (server, `DuelPadService`): the longest-waiting player whose choice **overlaps** yours (`Scope.overlap`:
  "all my subjects" means the subjects the website says you take). You play a Duel Arena 1v1 asked only about the
  overlap (CS + Business vs CS = CS; CS ch 1, 2, 5, 9 vs CS ch 2, 9, 12 = ch 2 and 9). No overlap, no match.
  Stepping off the pad stops waiting. Entry and winnings are the normal Duel Arena ones (the website decides).
- **Every question round** uses each student's own subjects and level from the website, general questions as the
  fallback. With a scope, only questions inside it count: the game checks each question's `course` and chapter
  `number` itself (asking for 20, twice if needed), so it works with the website as it is now. The website can do
  the filtering (and put chapters the student has already done a quiz on first) once API v7 is installed:
  `docs/website-requests/` (SQL + the route change). The game turns that on by itself when the ping says api 7.

### Quiz Battle
A fight with books on a floating round stage (click or tap to swing, knockback). Knocked off or out of health = out;
last one (or team) standing wins; at 75 seconds the most health left (as a share of their maximum) wins.
`Config.QuizBattle`, ranking in `src/shared/QuizBattleRules.luau` (tested).

### Sprinting and riding
Hold Shift (L3 on a gamepad; a Sprint button on touch screens switches it on and off): 28 instead of 16.
Press **R** (Y on a gamepad, the Ride button on touch screens, or "Ride your pet" in the Pets menu) to ride the pet
that's out: it grows to about 2.6 studs tall, is welded under you and you sit on its back. **Walk 16, sprint 28,
ride 30, ride + sprint 38** (`Config.Ride`, `Config.moveSpeed`). Both are off during mini-games: joining a match
takes you off your pet. Sitting down, dying or changing pet also ends the ride; press R again to get off.

### The study flat and study desk
Every player with a school plot also gets a small flat just outside its gate (left of the road, with a path to it):
the Home layout is `src/shared/HomeCatalog.luau`, prices and buying rules `HomeRules.luau`, the study screen's rules
`StudyRules.luau`, the server `Services/HomeService.luau` and `Services/StudyService.luau`, the models
`Builders/Home/` (one module per item), the screens `client/UI/HomePanel.luau` (menu > My Home) and `StudyPanel.luau`.
- **Free for everyone (the comeback rule):** the flat and a study desk (desk, books, notebook, chair) from the first
  visit, no week gates, linked or not. The rest is a shop of its own (My Home): desk lamp 40, revision wall 60,
  rug 30, plant 30, bookshelf 80, sofa 100, bed 120, study PC 150 coins; the A Level fast track pays its usual
  share. Bought once each through `spend` (`home:<id>`, request id `home-<userId>-<id>`: charged once ever).
  Owned items are kept in the DataStore `Home_v1`. Nothing here gives coins, tokens or Robux.
- **Sitting at the study desk or the study PC** opens the study screen; standing up closes it.
  - Notes: the student's notes and their tutor's (`notes`, through Roblox's text filter), by subject.
  - Questions: a calm round of `Config.Study.Questions` (5) questions on one subject or all of them, 25 seconds
    each, then a 20-second rest. Same questions as the mini-games (mistakes come back too); answers go to
    `quiz_answers` with `game: "study_desk"` (XP within the daily cap, wrong ones on the Mistakes page). Not linked:
    general questions, still works. Standing up stops the round.
  - Homework: what's still to hand in, soonest first, late ones in red with "hand it in when you can" (API v8,
    requested in `docs/website-requests/0049_game_study_desk.sql`; until then the tab says it isn't connected).
- While a study round runs the player can't join a mini-game queue (and the other way round).

### Sitting
Chairs, stools and benches in the buildings have a **Sit** prompt (E). Sitting is always a choice: the seats never
grab someone who walks into them. Jump to get up. The prompt hides while a seat is taken; no sitting in a match.
Builders mark the spots with `Kit.seat` (an invisible Seat on the seat's top); `Services/SeatService.luau` adds the
prompts. 37 spots in a full school: study desk, classroom, computer room, lab stools, library benches, garden.

---

## Website API the game expects

API version 6 (the contract is `docs/ROBLOX-API.md` on the website branch). Every call is
`POST <ApiUrl>/api/game` from Roblox **servers** only, JSON body with an `action`, header `x-game-key: <ROBLOX_GAME_KEY>`.
`roblox_id` is always `Player.UserId` read on the server. Everything is in `src/server/Services/Api.luau`
(`Api.Path`, `Api.Actions`, and `Api.normalizeBalance` / `Api.normalizeMatch` for the answers).

| Action | Used for | Game function |
|---|---|---|
| `ping` | is the website set up; on start, `Api.checkVersion` switches the v6 actions off if api or db < 6 | `Api.ping` |
| `events` | the tutor's exam week double XP and live quiz, every 20 seconds (v6, added later; missing or failing = off) | `Api.events` |
| `link` | typing the 6-character code | `Api.link` |
| `profile` | tier, coins, tokens, `days_enrolled`, `alltime_xp`, `week_xp`, `track`, `milestones`, `theme`, `name` (that player only) | `Api.profile` |
| `wallet` | tokens, coins, the mini-game rules now | `Api.wallet` |
| `questions`, `result` | match questions and XP (ready, not used yet) | `Api.questions`, `Api.result` |
| `minigame_start` / `_finish` / `_cancel` | mini-game entries and prizes | `Api.minigameStart` / `Finish` / `Cancel` |
| `spend` | coins for upgrades and pets (`tycoon:<upgradeId>`, `pet:<petId>`, one request id per purchase) | `Api.spend` |
| `convert` | tokens into coins, steps of 2, weekly coin cap | `Api.convert` |
| `boost` | tycoon stages and best pet, on join / stage done / pet bought | `Api.setBoost` |
| `speedup_questions`, `speedup` | revision questions that cut a build's timer (v4) | `Api.speedupQuestions`, `Api.speedup` |
| `leaderboard` | the all-time and weekly boards | `Api.leaderboard` |
| `notes` | the Book of Knowledge pages and the study desk's Notes tab (v6; `subject` in v8) | `Api.notes` |
| `homework` | the study desk's Homework tab (v8, requested in `docs/website-requests/`) | `Api.homework` |
| `milestone` | `tycoon_complete`, `as_one_year` (v6) | `Api.milestone` |
| `quiz_answers` | every question round's answers, with `game` (v6) | `Api.quizAnswers` |
| `duel_result` | a Duel Arena result (v6) | `Api.duelResult` |

`spend`, `convert` and `boost` are API v3 (website SQL `0042_game_spend_convert.sql`). A repeated request id
charges nothing and still answers ok, so the item is given whenever `ok` is true and never when it is false.

### Switches
`Api.Live` (`Api.luau`) has one flag per v6 action, all on. When the server starts, `Api.checkVersion` pings the
website: if it answers api or db below 6 (or `sql_update_needed`), the flags go off for that server with a warning
in the Output, and the game carries on without those calls. The v5 `track` and `tycoon_complete` actions are gone
(now `profile.track` and `milestone`); the game uses neither. Nothing more is needed from the website for the game
as built. The v7 and v8 actions (question scope; the study desk's homework and note subjects) wait for the
website requests in `docs/website-requests/` and switch on by themselves when the ping says api and db 7 / 8.

---

## Files

```
default.project.json        Rojo: what goes where in Studio
src/shared/                 ReplicatedStorage.Shared (server + client)
  Config.luau               every number: caps, entry, fast track, timer cut
  TycoonCatalog.luau        stages, upgrades, prices, timers, positions
  TycoonRules.luau          pure tycoon rules (tested)
  BoostRules.luau, PetCatalog.luau  boost maths (tested) and the pets
  MiniGameRules.luau        pure token rules (tested)
  LinkCode.luau, Theme.luau, Net.luau, Format.luau
  Tracks.luau, Boards.luau  level tracks and milestones; leaderboard week maths, Mauritius time (tested)
  IsoTime.luau              reads the website's dates (tested)
  (client) Intro.luau       first-join cinematic and tutorial
  Scope.luau                1v1 pad choices: clean, overlap, does a question fit (tested)
  Owner.luau                who is the owner (server only) and the owner colours (tested)
  SoundKit.luau             plays Config.Sounds; day/night music, hit tone, clicks (tested)
  Titles.luau, VoteCatalog.luau  titles and trails; the monthly vote (tested)
  QuizBattleRules.luau      Quiz Battle edge and ranking (tested)
  QuestionPick.luau         choosing a player's questions: their own first, then general (tested)
  MiniGameCatalog.luau      the games players choose from, their modes, questions and gear tiers
  PushRules.luau            the push glove: strength, chains, floats, caps (tested)
  MistakeRules.luau         mistakes come back: saving, due dates, clearing (tested)
  EventRules.luau           tutor events: reading `events`, the live quiz's timing and scoreboard (tested)
  Places.luau               the walk-in buildings and their interaction spots
  HomeCatalog.luau, HomeRules.luau, StudyRules.luau  the study flat, its shop, the study screen (tested)
src/server/                 ServerScriptService.Server (never visible to players)
  Main.server.luau          starts everything
  Services/Api.luau         the only door to the website
  Services/MockBackend.luau fake website for Studio tests
  Services/...              Link, Economy, Tycoon, MiniGame, Profiles, State, Remotes, Store, Boosts, PetService,
                            Leaderboard, Awards (milestones, votes, titles), Place (walk-in interactions),
                            Seat (sit prompts); PetService also does riding; MistakeService (mistakes come
                            back), EventService (tutor events), LiveQuizService (the hub's live quiz)
  Places/<id>.luau          one interaction handler per walk-in building ("coming soon" for now)
  Builders/Tycoon/*.luau    one module per tycoon model (26), swap any for a custom mesh later
  Builders/Kit.luau         part helpers (blocks, wedges, cylinders, unions), Shell.luau walls, Scaffold.luau
  Builders/Pets/*.luau      one module per pet model (5)
  Builders/Home/*.luau      one module per study flat item (10): Flat, HomeDesk, DeskLamp, StudyPC, ...
  Builders/Arena/           mini-game arenas
  MiniGames/                FallingTiles, OrbRush, QuizBattle, ObbyOfKnowledge, DuelArena, PushOff (+ QuizRound,
                            QuizFallback), Push (the glove), Questions, Common
  World/                    Hub (plaza, kiosks, pads, lighting) and Plots
src/client/                 StarterPlayerScripts.Client: HUD, link screen, build menu, converter, mini-games, pets,
                            awards, the Quiz Battle card, sprinting and riding (Sprint.luau), confetti,
                            music and sound (Audio.luau)
tests/run.luau              1083 checks of the rules and the campus layout (run with Lune)
docs/FUTURE-IDEAS.md        later ideas: interactables in each room, base customisation (not built)
tools/preview/              renders builder output to images outside Roblox
```

To swap a model for a custom mesh later: replace the body of its builder module so it clones your mesh, keeps the
same name and returns a Model at the given origin. Nothing else needs to change.

## Campus layout (tycoon plots)

- Each plot is `Catalog.PlotSize` = 300 studs square. Positions in `TycoonCatalog.luau` are in plot studs.
- Builders still work in their own small units. `Builders/Campus.luau` runs a builder and then scales the model
  by `Catalog.BuildScale` (1.5) about its origin, using `Kit.scale`, so the buildings are bigger without rewriting each builder.
- Plots sit on a ring of radius `Hub.PlotRadius` (550), leaving about 29 studs between neighbours. Hub roads lead
  straight to each plot's gate.
- `Plots.luau` lays a connected walkway network on every plot, planned like a real campus quad: a gate avenue, a
  front cross path, a courtyard ring, a back cross path, side lanes and steps up to each door.
- `Catalog.DecorSlots` lists open spots (with radius) for later player customisation. The tests check that every
  slot stays clear of every building.
- Walk-in places: every building can be walked into by a group, and each has one interaction spot
  (`Kit.place(model, id, cf)`, an invisible marker). `Shared/Places.luau` lists the places (building, prompt text,
  where the spot is). `Services/PlaceService.luau` puts a prompt on the spot when the building goes up and sends
  each use to that place's own module in `Server/Places/<id>.luau`. Those are placeholders ("coming soon") for now,
  one file per place, so each interaction can be written on its own. Check doorways and room size with
  `python3 tools/preview/walkin.py tycoon.json` after a harness `tycoon` dump: it walks a player-sized body in
  from each front door.
- Book page text: `PAGE_TEXT_ROTATION` in `World/Hub.luau` (90). If the text reads upside down in Studio, use -90.
- Flicker check: dump a built stage with the harness and look for coplanar faces of different colour,
  material or transparency that overlap. The fully built campus has none.

## For developers (Claude)

```
cd roblox
lune run tests/run                                 # rules + layout: [OK] 451 passed
rojo sourcemap default.project.json -o sourcemap.json
luau-lsp analyze --definitions=globalTypes.d.luau --sourcemap=sourcemap.json src   # Roblox type check, clean
rojo build default.project.json -o /tmp/academy.rbxlx
lune run tools/preview/harness.luau /tmp/academy.rbxlx tycoon x out.json   # runs every builder, dumps parts
```

`globalTypes.d.luau` comes from the luau-lsp repo (scripts/globalTypes.d.luau). Previews: serve `tools/preview` over
HTTP with `three` installed and run `shoot.cjs` with Playwright. Lune's `CFrame.lookAt` points the opposite way to
Roblox's; the harness patches it.

Not yet tried in real Roblox Studio (none available where this was written): the type check, the Rojo build, the
rule tests and running every builder all pass, but physics, ProximityPrompts, CSG and DataStores only run in Studio.
