## Deployment

- Keep **separate environments**: development, testing (staging) and production.
- Deploy the same way every time, ideally automatically (CI/CD), so the final demo isn't the first real deployment.
- Have a **rollback** plan: how to go back to the last good version in a minute.
- Database changes need migrations that are safe to run twice (like your `supabase/updates` files).

## Documentation that gets used

| For | Write |
|---|---|
| Users | a short guide with screenshots of the main tasks |
| Future developers | README: how to run it, the architecture, how to deploy |
| The client | what was delivered, known limits, how to maintain it |

## The final presentation

1. Start with the problem and who has it (one minute).
2. Live demo of the main user journey (have a recorded backup video in case the Wi-Fi dies).
3. Architecture and the most interesting technical decision.
4. What you'd do next and what you learned.
5. Practise with a timer. Every team member speaks.

## Reflection

Markers want specific reflection: not "we learned teamwork" but "our sprint 3 slipped because two of us edited the same file; we started short daily merges and it didn't happen again".

## Check yourself

1. Why should the demo not be the first deployment?
2. What belongs in a developer README?
3. Rewrite "we learned communication" as a specific reflection.
