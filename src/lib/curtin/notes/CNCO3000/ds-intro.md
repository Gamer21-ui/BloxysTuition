[!] Built from the 2020 handbook description and standard distributed systems material. Check the outline.

A **distributed system** is many computers that work together and look like one system to the user. Your Bloxy site is one: browsers, Vercel's servers, Supabase's database and your Roblox game, talking over the network.

## Why distribute

- **Scale**: more machines handle more users.
- **Availability**: if one fails, others carry on.
- **Location**: put servers near users.

## Why it's hard: the eight fallacies

New designers assume these, and every one is false:

1. The network is reliable.
2. Latency is zero.
3. Bandwidth is infinite.
4. The network is secure.
5. Topology doesn't change.
6. There is one administrator.
7. Transport cost is zero.
8. The network is the same everywhere.

## Architectures

| Style | Idea | Example |
|---|---|---|
| Client-server | clients ask, a server answers | your website |
| Multi-tier | web tier, application tier, database tier | most business apps |
| Peer-to-peer | every node is client and server | BitTorrent |
| Microservices | many small services, each with one job, talking over the network | big web companies |
| Event-driven | services publish and react to events | your site's Realtime updates in battles |

## Partial failure

In one computer, things work or crash together. In a distributed system, **some parts fail while others keep going**, and a slow reply looks exactly like a dead server. Every design question in this unit comes back to that.

## Check yourself

1. Name three of the eight fallacies.
2. Why does a timeout not tell you whether the other side did the work?
3. Which architecture style is your Bloxy site?
