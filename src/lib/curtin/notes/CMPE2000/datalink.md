The data link layer moves **frames** between two devices on the same link and catches transmission errors.

## Framing

The receiver must know where a frame starts and ends. Ethernet uses a preamble and fixed header fields. Other protocols use flag bytes with **byte stuffing** or **bit stuffing** so the flag never appears inside the data.

## Error detection

| Method | Idea | Catches |
|---|---|---|
| **Parity bit** | one extra bit so the count of 1s is even (or odd) | any single-bit error, misses two flipped bits |
| **Checksum** | add up the data in chunks | many errors; used in IP, TCP, UDP headers |
| **CRC** | divide the data (as a polynomial) by a generator, send the remainder | burst errors; used in Ethernet's FCS |

CRC by hand: append r zeros (r = degree of the generator), divide using XOR (no carries), and the remainder replaces the zeros. The receiver divides the whole frame; remainder 0 means no error detected.

## Ethernet and MAC addresses

A MAC address is 48 bits, written like `3c:7c:3f:12:ab:90`. The first half usually identifies the maker. `ff:ff:ff:ff:ff:ff` is broadcast.

An Ethernet frame: destination MAC, source MAC, type (0x0800 means IPv4 inside), the data (46 to 1500 bytes), and a 4-byte CRC.

## Switches

A switch learns which MAC address is on which port by reading **source** addresses, then forwards frames only to the right port. Unknown destination: send it out of every port (**flooding**). This is why switches replaced hubs: no collisions between ports.

## ARP

To send to an IP address on your own network, your computer needs its MAC address. **ARP** broadcasts *who has 192.168.1.20?*, and that device replies with its MAC. Run `ip neigh` to see your ARP cache.

## Check yourself

1. Why does a single parity bit miss two flipped bits?
2. How does a switch learn where each device is?
3. What question does ARP answer?
