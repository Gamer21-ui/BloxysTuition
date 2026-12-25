# Game plans (tutor only)
**O Level Computer Science (2210) · Chapter 2: Data transmission**

## Packet Post Office
**Idea:** A message is cut into numbered postcards that travel across a map of routers from Flacq to Mumbai, with some routes blocked at random.

**How it plays:** Each player is a router with three exits. They read the destination IP on each card and pass it on; blocked routes force detours, so cards arrive jumbled. The receiver must rebuild the message by packet number and ask for any missing number to be resent. Scoring rewards a correctly reassembled message, not speed.

**Teaches:** 2.1

## Noise Gremlin
**Idea:** A gremlin flips bits in bytes as they travel. Students choose which error check to attach before sending and see whether the gremlin gets caught.

**How it plays:** Each round the gremlin flips 0, 1 or 2 bits. Players pick parity, a parity block, a checksum or an echo check, then predict whether the error will be detected and located. Two flipped bits beat simple parity, so players learn the limits of each method. Final round adds an ARQ timer that resends packets with no acknowledgement.

**Teaches:** 2.2
