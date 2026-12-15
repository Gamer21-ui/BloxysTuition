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
- Hook for later: one build-timer cut function (Phase 8).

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

- Link codes: `ABC234` = O Level student, `FAST22` = A Level student (fast track).
- Test students start with 9,000 coins, 60 tokens and 400 days enrolled, so every stage is open
  (change `START` at the top of MockBackend to try the week-gates).
- Mini-games need 2+ players: Test tab > Clients and Servers > **2 players** (1v1) or **4 players** (Team), Start.
  Each test window links with its own code.

### Connecting to the website (when the API is deployed)

The game needs the site address and the same secret as `ROBLOX_GAME_KEY` in Vercel. Two ways; use the first for
the published game:

1. **Roblox Secrets** (best: the key never sits in the place file).
   Creator Hub > your experience > Secrets > Add:
   - `bloxy_api_key`: value = the game key, domain = your site's domain (e.g. `yoursite.vercel.app`).
   - `bloxy_api_url`: value = `https://yoursite.vercel.app`, same domain.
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

- Entry 5 tokens; the entries make the pot. 1v1 and Team: the winners split it. Free-for-all: 50/30/20% for
  1st/2nd/3rd (60/40 with three paid players). A draw gives entries back.
- Most a student can win a day: **1v1 10, Team 15, Free-for-all 20, all modes together 30**. Wins are cut to what's
  left; the rest isn't paid out.
- After **3 games in a day against the same opponent**, games with them pay nothing (and cost nothing).
- Unlinked, fewer than 5 tokens or capped = plays "for fun" (no entry, no prize); a game pays only if at least two
  opponents are paid.
- Mini-game winnings are **never boosted** (`Boosts.getMultiplier(_, "minigame")` always returns 1, and the mini-game
  code doesn't call Boosts at all).
- The day resets at midnight UTC (`DayStartUtcOffsetHours`).

My reading of "token caps 1v1 10, team 15, free-for-all 20, total 30 a day": per-mode daily caps plus an overall daily
cap. If you meant "most you can win in one game", change `Rules.payouts` in `src/shared/MiniGameRules.luau` (one place).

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
`award_xp` to study rewards, **before** its caps (`supabase/migrations/0041_game_boosts.sql`, run by hand).
Mini-game prizes, conversions and tokens are never boosted. Pets are bought like upgrades (`pet-<userId>-<petId>`
request id, so each is charged once ever) and are saved in the `Pets_v1` DataStore. Pet models: `Builders/Pets/`.

### Hook for later

- **Phase 8 revision questions**: `TycoonService.cutBuildTimer(player, seconds, reason)` takes time off the running
  build and returns the seconds taken off. It never cuts more than half of a build's timer in total
  (`Config.Tycoon.MaxTimerCut`, rule in `TycoonRules.cutTimer`, tested).

---

## Website API the game expects

All calls are `POST <ApiUrl><route>` from Roblox **servers** only, JSON body, header `x-game-key: <ROBLOX_GAME_KEY>`.
`roblox_id` is always `Player.UserId` read on the server. Routes and header name are at the top of
`src/server/Services/Api.luau`; field names are mapped in `Api.normalizeBalance`, which already accepts a few
alternatives (e.g. `tokens` or `token_balance`, `days_enrolled` / `weeks_enrolled` / `enrolled_at`).

| Route | Body | Answer |
|---|---|---|
| `/api/roblox/link` | `roblox_id, code` | `{ok:false, error}` or `{ok:true, ...balance}` |
| `/api/roblox/balance` | `roblox_id` | `{linked:false}` or the balance below |
| `/api/roblox/convert` | `roblox_id, tokens, request_id` | `{ok, ...balance}`; same `request_id` twice converts once |
| `/api/roblox/spend` | `roblox_id, currency ("coins" or "tokens"), amount, item, request_id` | `{ok, duplicate?, ...balance}`; same `request_id` charges once |
| `/api/roblox/minigame` | `roblox_id, match_id, mode, game, place, players, paid, tokens, refund, opponents[], request_id` | `{ok, ...balance}`; pays `tokens + refund` once per `request_id` |
| `/api/roblox/boost` | `roblox_id, stages (0-7), pet ("" or a pet id)` | `{linked, xp_mult, coin_mult}` (SQL `game_set_boost`) |

Balance: `{linked:true, name, coins, tokens, tier ("O"/"AS"/"A"), days_enrolled (or weeks_enrolled or enrolled_at),
convert_step, convert_rate, convert_max}`. `{ok:false, error:"..."}` messages are shown to the student as they are,
so keep them short and friendly.

The website should check the mini-game caps again (it can count `minigame` reports per day), so a broken or
modified game server can never pay out more than the rules allow. Item names: `tycoon:<upgradeId>`,
`pet:<petId>` and `minigame:<matchId>`.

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
src/server/                 ServerScriptService.Server (never visible to players)
  Main.server.luau          starts everything
  Services/Api.luau         the only door to the website
  Services/MockBackend.luau fake website for Studio tests
  Services/...              Link, Economy, Tycoon, MiniGame, DailyLedger, Profiles, State, Remotes, Store, Boosts, PetService
  Builders/Tycoon/*.luau    one module per tycoon model (26), swap any for a custom mesh later
  Builders/Kit.luau         part helpers (blocks, wedges, cylinders, unions), Shell.luau walls, Scaffold.luau
  Builders/Pets/*.luau      one module per pet model (5)
  Builders/Arena/           mini-game arenas
  MiniGames/                FallingTiles, OrbRush, Common
  World/                    Hub (plaza, kiosks, pads, lighting) and Plots
src/client/                 StarterPlayerScripts.Client: HUD, link screen, build menu, converter, mini-games, pets
tests/run.luau              195 checks of the economy and boost rules (run with Lune)
tools/preview/              renders builder output to images outside Roblox
```

To swap a model for a custom mesh later: replace the body of its builder module so it clones your mesh, keeps the
same name and returns a Model at the given origin. Nothing else needs to change.

## For developers (Claude)

```
cd roblox
lune run tests/run                                 # economy rules: [OK] 161 passed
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
