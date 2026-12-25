## User stories

"As a **(who)**, I want **(what)**, so that **(why)**."

> As a student, I want to see this week's homework on my phone's home screen, so that I don't miss a deadline.

Each story has **acceptance criteria**: testable conditions that say when it's done.

- Given I have 2 homework items due this week, when I open the app, then both appear with their due dates.

Good stories are **INVEST**: Independent, Negotiable, Valuable, Estimable, Small, Testable.

## Scrum in one page

- **Product backlog**: every wanted story, ordered by value.
- **Sprint** (1 to 2 weeks): the team picks stories it can finish.
- **Daily stand-up** (15 min): what I did, what I'll do, what's blocking me.
- **Sprint review**: demo to the client. **Retrospective**: what to keep, stop, start.
- **Definition of done**: coded, reviewed, tested, merged, deployed.

## Estimation

Teams estimate in **story points** (relative size: 1, 2, 3, 5, 8...) rather than hours, often with **planning poker** so quiet people's views count. **Velocity** (points finished per sprint) tells you how much fits next time.

## Git workflow for a team

- `main` is always deployable.
- Each story gets a branch; changes go in through a **pull request** that someone else reviews.
- Small PRs get reviewed fast; huge ones sit for days.
- Never commit secrets; use `.env` files that git ignores.

(Your own repo already works like this: features on branches, merged when ready.)

## Check yourself

1. Write a user story and two acceptance criteria for a feature of your Bloxy site.
2. What's the difference between a sprint review and a retrospective?
3. Why estimate in points rather than hours?
