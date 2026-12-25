The physical layer sends bits as signals: voltages on copper, light in fibre, radio waves for Wi-Fi.

## Words that get mixed up

- **Bandwidth** (in Hz): the range of frequencies a channel carries.
- **Bit rate** (in bits per second): how many bits you send per second.
- **Baud rate**: how many signal changes (symbols) per second. With L levels, each symbol carries log2(L) bits, so bit rate = baud x log2(L).

## Two limits

**Nyquist** (noiseless channel): max bit rate = 2 x B x log2(L)

- B = bandwidth in Hz, L = number of signal levels.
- More levels means more bits per symbol, but levels get closer together and noise confuses them.

**Shannon** (noisy channel): capacity C = B x log2(1 + S/N)

- S/N is a plain ratio. From decibels: S/N = 10^(dB / 10). 30 dB means 1000.
- No trick of signal levels can beat Shannon's limit on that channel.

Use both: Nyquist tells you how many levels you'd need, Shannon tells you the ceiling.

## Media

| Medium | Notes |
|---|---|
| Twisted pair (Cat5e/Cat6) | cheap, up to 1 to 10 Gbps over 100 m, twisting cancels interference |
| Fibre | light, huge bandwidth, long distances, immune to electrical noise |
| Wireless | shared air, interference, distance and walls matter |

## Encoding

Bits become signals with a **line code**. **Manchester** encoding (used by old 10 Mbps Ethernet) puts a transition in the middle of every bit, so the receiver can keep its clock in sync, at the cost of doubling the signal rate.

## Check yourself

1. What's the difference between bandwidth and bit rate?
2. Convert 20 dB to a plain S/N ratio.
3. Why can't you increase signal levels forever to go faster?
