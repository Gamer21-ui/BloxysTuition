Everything in a computer is bits. What they *mean* depends on how you read them.

## Bases

| Decimal | Binary | Hex |
|---|---|---|
| 0 | 0000 | 0 |
| 9 | 1001 | 9 |
| 10 | 1010 | A |
| 15 | 1111 | F |
| 47 | 0010 1111 | 2F |
| 255 | 1111 1111 | FF |

One hex digit is exactly 4 bits, so hex is a short way to write binary. Convert by groups of four.

## Unsigned and signed integers

- **Unsigned** n bits: 0 to 2^n - 1 (8 bits: 0 to 255).
- **Two's complement** n bits: -2^(n-1) to 2^(n-1) - 1 (8 bits: -128 to 127). The top bit has weight **-2^(n-1)**.

To negate in two's complement: **flip every bit, then add 1**. So -5 in 8 bits: 5 = 0000 0101, flip = 1111 1010, add 1 = 1111 1011.

Why it's used: addition works the same for signed and unsigned, and there's only one zero.

**Overflow**: adding two positives that gives a negative (or two negatives giving a positive). In C, signed overflow is undefined behaviour; unsigned arithmetic wraps around.

## Bit operations in C

~~~c
#include <stdio.h>

/* Prints the 8 bits of a byte, highest first. */
static void bits(unsigned char x)
{
    int i;
    for (i = 7; i >= 0; i--) {
        putchar((x >> i) & 1 ? '1' : '0');
    }
    putchar('\n');
}

int main(void)
{
    unsigned char flags = 0;

    flags |= 1u << 3;        /* set bit 3 */
    flags |= 1u << 0;        /* set bit 0 */
    bits(flags);             /* 00001001 */
    flags &= ~(1u << 3);     /* clear bit 3 */
    bits(flags);             /* 00000001 */
    bits((unsigned char) -5);/* 11111011: two's complement */
    return 0;
}
~~~

Masks and shifts are how drivers, network headers (like the TCP flags) and file permissions (`chmod 755`) are handled.

## Characters

ASCII uses 7 bits: 'A' is 65 (0x41), 'a' is 97 (0x61), '0' is 48. That's why `c - '0'` turns a digit character into its value. UTF-8 extends ASCII to every language using 1 to 4 bytes.

## Check yourself

1. Write 0xB7 in binary and decimal.
2. What is the 8-bit two's complement of -1?
3. What does `x & (x - 1)` do to the lowest set bit of x? Try it on 12.
