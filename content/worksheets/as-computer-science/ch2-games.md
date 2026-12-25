# Game plans (tutor only)
**AS Level Computer Science (9618) · Chapter 2: Communication**

## Packet Courier
**Idea:** Students play a router in a map of Mauritian towns, each a network with its own IP range. Packets arrive and must be forwarded by reading the destination IP, not the name on the parcel.

**How it plays:** Packets drop onto a conveyor showing a destination IP. The player drags each one to the correct exit link. Private addresses (192.168.x.x) must be rejected at the internet exit. Speed increases each level; a mistake sends the packet the wrong way and costs time.

**Teaches:** 2.1 (routers, IPv4, public vs private)

## Buffer Bucket
**Idea:** A bucket (the buffer) is filled by a pipe whose flow is the bandwidth and drained by a tap whose flow is the video bit rate.

**How it plays:** Students choose a video quality and when to press Play. A random network wobble changes the pipe flow. If the bucket empties, the video freezes. They win by keeping the film running for 60 seconds, learning why you wait for the buffer and why bit rate must fit bandwidth.

**Teaches:** 2.1 (bit streaming, buffering, bandwidth vs bit rate)
