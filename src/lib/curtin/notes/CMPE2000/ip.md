An IPv4 address is 32 bits, written as four bytes: `192.168.1.20`. Part of it names the **network**, the rest the **host**.

## CIDR prefixes

`/24` means the first 24 bits are the network part.

| Prefix | Mask | Addresses | Usable hosts |
|---|---|---|---|
| /24 | 255.255.255.0 | 256 | 254 |
| /25 | 255.255.255.128 | 128 | 126 |
| /26 | 255.255.255.192 | 64 | 62 |
| /27 | 255.255.255.224 | 32 | 30 |
| /30 | 255.255.255.252 | 4 | 2 |

Usable hosts = 2^(32 - prefix) - 2. The two you lose are:

- the **network address** (host bits all 0), which names the subnet;
- the **broadcast address** (host bits all 1), which reaches every host on it.

## Subnetting fast

1. Block size = 256 - the last non-255 byte of the mask (for /26 that's 256 - 192 = 64).
2. Subnets start at multiples of the block size in that byte: 0, 64, 128, 192.
3. Find which block the address falls in: that start is the network address.
4. The next block's start minus 1 is the broadcast address.

Example: 172.16.4.100/26. Block 64; 100 is in the block starting at 64. Network 172.16.4.64, broadcast 172.16.4.127, hosts .65 to .126.

## Private addresses and NAT

These ranges are for private networks and are never routed on the internet: `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`. Your home router uses **NAT** to share one public address between all your devices, rewriting addresses and ports on the way out and back.

## Check yourself

1. How many usable hosts in a /28?
2. What is the broadcast address of 192.168.1.130/26?
3. Why can't 10.1.2.3 be reached directly from the internet?
