## Requirements, again

From Requirements Engineering (CMPE2002): **functional** requirements (what it does) and **non-functional** ones (how well: performance, security, usability, availability). Capstone markers look for non-functional requirements that are **measurable**: "pages load in under 2 seconds on 4G", not "fast".

## Design documents that earn their keep

| Document | Shows |
|---|---|
| Architecture diagram | the main parts and how they talk (like docs/ARCHITECTURE.md in your repo) |
| Data model | entities and relationships (ER diagram) |
| UI wireframes | key screens, before coding |
| API description | endpoints, inputs, outputs, errors |
| Test plan | what will be tested and how |

Keep them short and current. A diagram that's out of date is worse than none.

## Risk management

A **risk register**: each risk with its likelihood (1 to 5), impact (1 to 5), score (likelihood x impact), an owner and a plan.

| Risk | L | I | Score | Plan |
|---|---|---|---|---|
| A member drops the unit | 2 | 4 | 8 | share knowledge; no single owner of any part |
| Client changes requirements late | 3 | 3 | 9 | fortnightly demos; written sign-off on scope |
| Hosting free tier runs out | 2 | 3 | 6 | check limits in week 1; budget alert |

Review it every sprint.

## Choosing technology

Pick what the team can learn in time, not what's newest. Write down **why** you chose each piece (that reasoning is often marked).

## Check yourself

1. Rewrite "the system should be secure" as a measurable requirement.
2. What does a risk register score, and how?
3. Why does a stale diagram do harm?
