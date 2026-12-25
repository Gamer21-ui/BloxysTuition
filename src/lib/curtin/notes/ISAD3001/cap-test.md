[!] As with Capstone 1, deliverables change each year. These notes cover the finishing skills every capstone needs.

## Testing levels

| Level | Tests | Example in your site |
|---|---|---|
| **Unit** | one function alone | `levelFromXp` returns the right level |
| **Integration** | parts together | a server action calls the database function correctly (like `scripts/dev/game-api-check.ts`) |
| **System / end-to-end** | the whole app as a user would | sign in, hand in homework, see it marked |
| **Acceptance** | does it meet the client's criteria? | the acceptance criteria on each user story |

Your repo already has database tests (`supabase/tests`), which is more than most capstone teams start with.

## Good tests

- Test the **edges**: empty input, one item, the maximum, invalid values (boundary value analysis).
- Test the **unhappy paths**: what happens when the network fails or the user cheats?
- Automate them and run them on every push (CI).
- A bug found? Write a test that fails first, then fix it so the bug can't come back.

## Usability and performance testing

Run at least one round of think-aloud usability testing (see HCI) and one load test (many simulated users) before the final demo.

## Check yourself

1. Which test level checks a whole user journey?
2. What is boundary value analysis? Give the boundaries for a mark between 0 and 100.
3. Why write a failing test before fixing a bug?
