The transport layer gets data between **programs**, identified by **port numbers**, on two computers.

## TCP vs UDP

| | TCP | UDP |
|---|---|---|
| Connection | set up first (handshake) | none |
| Delivery | reliable, in order, no duplicates | best effort: may lose or reorder |
| Flow and congestion control | yes | no |
| Header | 20+ bytes | 8 bytes |
| Used for | web, email, file transfer, SSH | DNS, video calls, online games, streaming |

A game like Roblox prefers UDP-style traffic for movement: a late position update is useless, so resending it would only add lag.

## The three-way handshake

1. Client sends **SYN** with its starting sequence number.
2. Server replies **SYN-ACK**: its own sequence number, and acknowledges the client's.
3. Client sends **ACK**.

Closing uses FIN and ACK from each side.

## Reliability

Every byte has a **sequence number**. The receiver sends **ACKs** for what it got. If an ACK doesn't arrive before a timeout, the sender resends. The **sliding window** lets several segments be in flight before waiting for ACKs.

## Flow control vs congestion control

- **Flow control**: don't overwhelm the *receiver* (it advertises a window size).
- **Congestion control**: don't overwhelm the *network*. TCP starts slowly (**slow start**), grows the window, and halves it when it sees loss.

## Ports

Well-known ports (0 to 1023): 22 SSH, 53 DNS, 80 HTTP, 443 HTTPS. Your side uses a random high **ephemeral port** for each connection, so many connections to the same server can exist at once. `ss -tun` lists your current connections.

## Check yourself

1. Name the three segments of the handshake.
2. Why do games and video calls often use UDP?
3. What's the difference between flow control and congestion control?
