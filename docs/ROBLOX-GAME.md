# Roblox game: design notes

Status: **design agreed with Fun on 2026-12-14. Step 1 (website) built; the Roblox side starts at step 2.** Items marked (proposal) still need Fun's OK.

The game is one hub where students build their own **tycoon** (a school) and leave it to **fight** in arenas and
minigames. Fights and correct answers earn coins and XP that go back to the website, and the student's website level,
prestige and cosmetics power them up in the game.

## 1. Mistakes tab (website, all battles) [saved idea, Fun's request]

A page on the website where students see every question they got wrong, in any battle (website battles, Roblox PvP,
quiz duels, platform minigame), **grouped by chapter**, so they can find their weak spots and learn them again.

- Each mistake shows: the question, what they picked, the right answer, the explanation, and a link to that chapter's
  notes ("read the theory").
- Per chapter: count of mistakes, and whether they have since answered that question right ("fixed").
- After a Roblox PvP fight, the game tells them their mistakes are waiting on the website (with the count).
- Data: website battles already store every answer in `battle_answers` (question, choice, right/wrong). Game answers
  go into a new table alongside it. Questions already have `chapter_id` and `explanation`.
- (proposal) A "practise these again" button that turns a chapter's mistakes into a quick quiz. The site already has a
  `review` quiz kind (mistakes deck) to build this on.

## 2. Website <-> game link

- **Linking is verified in-game.** The website shows a short code (e.g. `BLOX-4821`, valid 10 minutes); the student
  types it in the game. The game server knows their real Roblox account, so nobody can claim someone else's.
  (Today's username-only link stays for the profile picture but is not trusted for rewards.)
- The game talks to the website through new API routes using a secret key kept only in Roblox server scripts
  (never in anything the player's computer can see).
- Students who haven't linked can still play, but earn nothing on the website and get base stats only.

## 3. Economy (both ways, capped)

Website -> game:
- **Level**: small stat boost and tycoon unlocks (higher level = more tycoon floors / rooms available).
- **Prestige**: the website's XP multiplier also boosts game earnings; each prestige gives an in-game aura/effect and
  title; Master Prestige gets a unique effect.
- **Cosmetics**: website title, name style and frame shown over their head in the game.

Game -> website:
- Correct answers always give XP (even when you lose the fight).
- Wins give bonus XP. **Since phase 3 (2026-12-15) wins pay study tokens, not coins:** mini-games take a 5-token
  entry and the winners share the pot (at most 10 a 1v1, 15 a team game, 20 a free-for-all, 30 a day; no tokens
  after 3 games a day against the same opponent). Coins only come from converting tokens on the website, under
  the weekly cap. See docs/ROBLOX-API.md.
- **Daily cap** on what the game can send back so it never outpaces studying. (proposal: 300 coins and 400 XP a day;
  Fun picks the real numbers, editable from the tutor panel.)
- Season XP counts game XP the same as website XP. (proposal)

## 4. Tycoon (idea 2)

- Each student owns a plot that grows into a school: rooms per subject (CS lab, Biology greenhouse, Business office...).
- Rooms produce coins slowly over time; upgrades cost in-game coins.
- Some upgrades need a website level, or a correct answer from that subject, to unlock.
- (proposal) Visiting another student's tycoon shows their website title and prestige.

## 5. PvP with the weapon draft (Fun's mode)

Modes: **1v1, 2v2, 1v2.**

1. **Draft question**: before choosing weapons, everyone gets the same question with a timer.
   - Nobody is stopped from answering when someone else answers first. Once **everyone** has answered (or the timer
     runs out), each player is told if they were right and whether they were faster or slower.
   - Fastest correct answer wins the draft -> can pick the **OP version** of a weapon class (sword, gun, ...).
   - Others pick the **base version**. If nobody is right, everyone gets base.
   - (proposal) In 2v2 each player is paired against one opponent for the draft; in 1v2 the solo player must beat both.
2. **Fight** with the chosen weapons.
3. **End screen**: winners/losers, XP and coins earned, and "you have N mistakes to review on the website".

Rewards: every correct answer earns XP; the win earns coins + XP (capped daily, section 3).
(proposal) In 1v2 the solo player earns double, the same rule as the website's 2v1 battles.

## 6. Other modes

- **Quiz duel**: head-to-head question race on a stage, like the website battles.
- **Platform minigame**: answer right and fast to shrink the opponent's platform or get a power-up; last one standing wins.

All modes log mistakes into the mistakes tab (section 1).

## 7. Build plan

Built in steps, each previewed and pushed only after Fun says so:

1. **Website**: mistakes tab (works for current website battles straight away), game link codes, and the game API
   (fetch profile, fetch questions, record answers + mistakes, award coins/XP with the cap). SQL update for Fun to run.
2. **Roblox core**: project setup, link-code screen, loading the student's level/prestige/cosmetics, the hub.
3. **Tycoon.**
4. **Weapon-draft PvP** (1v1, 2v2, 1v2).
5. **Quiz duel and the platform minigame.**

Tooling: Fun uses Roblox Studio. The game code will be a [Rojo](https://rojo.space) project in `roblox/`, so all
scripts sync into Studio in one go instead of pasting each one; a setup guide comes with step 2. Maps, models and
weapons are built in Studio.

## 8. Game API

The exact contract (route, secret header, every action's request and response, errors, retries, mini-game rules)
is in **docs/ROBLOX-API.md** (version 2, phase 3). Step 1 built `profile`, `link`, `questions` and `result`;
phase 3 added `ping`, `wallet` and the mini-game calls (`minigame_start`, `minigame_finish`, `minigame_cancel`),
and `result` stopped paying coins. Game XP still has the tutor's daily cap (Tutor HQ card) and does not keep the
study streak alive. Wrong answers appear on /mistakes and in the Fix my mistakes deck.
