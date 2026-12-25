## No shared clock

Every computer's clock drifts. **NTP** keeps them within milliseconds, but that's not enough to order events that happen close together on different machines.

## Lamport clocks

A logical clock that captures **happened-before** (->):

1. Each process keeps a counter C, starting at 0.
2. Before each event (including sending), C = C + 1.
3. A message carries the sender's C.
4. On receiving a message with timestamp t: C = max(C, t) + 1.

If a -> b then C(a) < C(b). The reverse isn't guaranteed: a smaller timestamp doesn't prove one event caused the other.

**Example**: P1 does an event (C=1), then sends to P2 (C=2, message carries 2). P2 has done 3 events (C=3) when the message arrives: C = max(3, 2) + 1 = 4.

## Vector clocks

Each process keeps a counter **for every process**. Comparing two vectors tells you whether one event happened before the other or whether they were **concurrent**, which Lamport clocks can't.

## Mutual exclusion and elections

- **Distributed mutual exclusion**: a central coordinator that grants a lock, a token passed around a ring, or everyone asking everyone (Ricart-Agrawala, using Lamport timestamps to break ties).
- **Leader election**: when the coordinator dies, the others choose a new one. The **bully algorithm**: the highest-numbered live process wins.

## Check yourself

1. Update the Lamport clock: local C = 7, a message arrives stamped 12.
2. What can vector clocks tell you that Lamport clocks can't?
3. In the bully algorithm, who becomes leader?
