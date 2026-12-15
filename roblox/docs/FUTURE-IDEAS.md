# Future ideas (not built)

Ideas for later, collected so they don't get lost. Nothing here is in the game yet. Each walk-in building already has
one interaction spot (`Kit.place`, `src/shared/Places.luau`) and its own handler file in `src/server/Places/<id>.luau`
that says "coming soon", so each idea below can be built on its own without touching the others.

## Interactables, room by room

### Classroom (`classroom`)
- The smart board asks one question from the student's subjects; the whole class can answer together, and the board
  shows how many got it right.
- A "teacher's desk" with today's study tip from the tutor.
- Seats you can sit in; when 3+ players sit, a short group quiz starts.

### Library (`library`)
- Take a book off the shelf: a fact or study tip, or one of the student's own notes from the website.
- A reading streak: open a book each day to keep it going (looks only).
- The ladder climbs to a top shelf with a rare "golden book" fact.

### Science Lab (`science`)
- A **periodic table** on the wall: click an element to see its symbol, number and one fact.
- Mix two flasks on the bench: a colour change, fizz or puff of smoke, with the real reaction written out.
- Specimen tanks: click to read about what's inside (biology facts).

### Greenhouse (`greenhouse`)
- A plant that grows a little each day the student studies on the website, and wilts gently if they stop.
- Water the planters for a short animation and a biology fact (photosynthesis, transpiration).

### Tech Block (`tech`)
- Sit at a terminal: a small code puzzle (what does this print?).
- A screen that shows the student's own progress: XP this week, streak, mistakes fixed.
- Server racks that light up more as the school grows.

### Great Hall (`great_hall`)
- Step on stage for an "assembly": the weekly leaderboard read out, with confetti for the top three.
- A shout-out board where the tutor's messages to the class appear.
- A trophy cabinet showing the student's milestones (Academy Architect, AS Graduate, monthly items).

### Clock Tower (`clock_tower`)
- Wind the clock once a day: a daily check-in that shows the study streak.
- A countdown to the next exam date set on the website.
- Climb a spiral stair to the belfry and ring the bell.

### Observatory (`observatory`)
- Look through the telescope: constellations at night (day/night cycle), each named after a subject or goal.
- A "star map" of goals: each finished chapter on the website lights a star.

## Base customisation (so no two schools look the same)

- **Decoration slots**: `Catalog.DecorSlots` already marks 10 open spots on every plot (kept clear of all buildings,
  tested). Players could place a statue, bench, fountain, flower bed or lamp in each.
- **Colour schemes** for the buildings: pick wall, trim and roof colours from a palette (only looks).
- **School name and crest** on the gate sign, chosen by the student.
- **Path styles**: stone, brick, wood; **lawn styles**: grass, flowers, autumn leaves.
- **Seasonal sets** unlocked by the monthly vote (winter lights, spring blossom).
- **Visit other schools**: a "visit" button on the hub plot list, with a like button for the best-looking school.
- Rules to keep: decorations are only looks, nothing is sold for Robux, and anything earned comes from studying or
  playing.

## From the Phase 9 plan (ideas only)

The plan file isn't in the repo, so these are short notes on the five titles Fun sent; the plan has the details.

- **Mistakes come back**: questions a student got wrong (the website's mistakes tab) come back in the game later,
  in the question rounds and the revision speed-ups, until they're answered right.
- **Exam countdown**: around February, a free tycoon build that counts down to the exams, so the school itself
  shows how close they are.
- **Study squads**: small groups of students who play and revise together, with shared goals.
- **Tutor events**: the tutor starts a special event for everyone (a quiz night, a double-XP hour) from the website.
- **Weekly parent report**: a short weekly summary for parents of what the student studied and achieved.
