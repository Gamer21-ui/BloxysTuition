## The three-layer hierarchical model

| Layer | Job | Typical gear |
|---|---|---|
| **Core** | move traffic between parts of the network as fast as possible; no filtering | fast layer 3 switches or routers |
| **Distribution** | routing between VLANs, policy, filtering, summarising routes | layer 3 switches |
| **Access** | connect end devices: PCs, phones, access points | layer 2 switches, PoE |

Small sites often merge core and distribution into a **collapsed core**.

Why hierarchy: each layer can grow without redesigning the rest, problems stay contained, and it's easier to troubleshoot.

## VLANs

A **VLAN** (virtual LAN) splits one physical switch into separate broadcast domains: staff, students, guests, cameras, each on its own VLAN and subnet.

- An **access port** belongs to one VLAN (where a PC plugs in).
- A **trunk port** carries many VLANs between switches, tagging each frame with its VLAN number (**802.1Q**).
- Traffic between VLANs must go through a router or layer 3 switch (**inter-VLAN routing**), which is where you filter it.

## Spanning Tree Protocol

Redundant links between switches create **loops**, and Ethernet frames have no TTL, so a broadcast would loop forever (a **broadcast storm**). **STP** (and the faster RSTP) blocks some ports to make a loop-free tree, and unblocks them if an active link fails.

## First-hop redundancy

PCs have one default gateway. If that router dies, they're cut off. **HSRP** or **VRRP** let two routers share one virtual gateway address; the standby takes over within seconds.

## Check yourself

1. What does the access layer do?
2. Why do VLANs need a router to talk to each other?
3. What problem does STP prevent?
