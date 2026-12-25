Real numbers are stored in **floating point**, like scientific notation in binary: sign x 1.fraction x 2^exponent.

## IEEE 754 single precision (32 bits)

| Sign | Exponent | Fraction (mantissa) |
|---|---|---|
| 1 bit | 8 bits, stored with a **bias of 127** | 23 bits, the bits after "1." |

Value = (-1)^sign x 1.fraction x 2^(exponent - 127)

Double precision (C's `double`) is 1 + 11 + 52 bits with a bias of 1023.

## Encoding a number: 0.15625

1. To binary: 0.15625 = 1/8 + 1/32 = 0.00101 in binary.
2. Normalise: 1.01 x 2^-3.
3. Sign 0, exponent -3 + 127 = 124 = 0111 1100, fraction 0100 0000 ... (the bits after "1.").
4. Bits: 0 01111100 01000000000000000000000 = 0x3E200000.

## Special values

- Exponent all 0s, fraction 0: **zero** (there's a +0 and a -0).
- Exponent all 0s, fraction not 0: **denormal** (very small, no hidden 1).
- Exponent all 1s, fraction 0: **infinity**.
- Exponent all 1s, fraction not 0: **NaN** (not a number, like 0.0 / 0.0).

## Why 0.1 + 0.2 != 0.3

0.1 has no exact binary form (like 1/3 in decimal), so it's rounded. Small errors add up. Never compare floats with `==`; check whether the difference is smaller than a tolerance. And never store money in floats: use whole cents in an integer.

## Check yourself

1. What's the bias for a 32-bit float's exponent?
2. Encode 5.75 (hint: 101.11 in binary).
3. Why is comparing two floats with == risky?
