# Game plans (tutor only)
**A Level Computer Science (9618) · Chapter 14: Communication and internet technologies**

## Stack Postman
**Idea:** A message is a parcel that each TCP/IP layer wraps with its own label on the way down and unwraps on the way up.

**How it plays:** Students drag the right header (HTTP request, TCP port and sequence number, IP addresses, MAC frame) onto the parcel in the right order at the sender, then remove them in reverse at the receiver. Wrong layer or wrong order bounces the parcel back with a hint about that layer's job.

**Teaches:** 14.1

## Switchboard Rush
**Idea:** Two networks run side by side: one reserves a whole lit-up path, the other lets packets hop through routers.

**How it plays:** Calls and file jobs arrive. Students decide which network gets each job. Circuit jobs block their path until done; packet jobs share links but arrive jumbled and must be reordered. Scoring rewards smooth voice (no delay spikes) and high total throughput, so students feel the trade-off.

**Teaches:** 14.2
