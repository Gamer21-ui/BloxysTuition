[!] Built from the unit's 2020 handbook description and standard network design material. Check the unit outline when it's released.

Network design starts with **what the organisation needs**, not with which router to buy.

## Top-down design

1. **Requirements**: business goals (what must work), technical goals (availability, performance, security, growth), constraints (budget, staff, existing gear).
2. **Logical design**: topology, addressing, routing, security.
3. **Physical design**: actual devices, cabling, rooms, wireless coverage.
4. **Test, document, deploy, monitor**, then improve.

## Characterising traffic

Who talks to whom, how much, and how sensitive it is to delay:

| Traffic | Needs |
|---|---|
| Voice and video calls | low delay and jitter, steady bandwidth |
| File transfers, backups | lots of bandwidth, delay doesn't matter |
| Web apps | moderate, bursty |
| Online games (like Roblox) | low delay above all |

## Availability

Availability = uptime / total time. "Three nines" (99.9%) allows about 8.8 hours of downtime a year; "five nines" about 5 minutes.

- Parts in **series** (all must work): multiply availabilities. 0.99 x 0.99 = 0.9801.
- Parts in **parallel** (any one is enough): 1 - (1 - A1)(1 - A2). Two 99% links in parallel: 1 - 0.01 x 0.01 = 99.99%.

That maths is why designs add redundant links and devices at the important points.

## Check yourself

1. Why start with requirements instead of equipment?
2. Two components at 99.5% in series: what's the total availability?
3. Which kind of traffic cares most about jitter?
