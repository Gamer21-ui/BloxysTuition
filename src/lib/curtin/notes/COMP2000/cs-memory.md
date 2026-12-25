Fast memory is small and expensive; big memory is slow and cheap. The **memory hierarchy** gets the best of both.

| Level | Size (roughly) | Time (roughly) |
|---|---|---|
| Registers | under 1 KB | under 1 ns |
| L1 cache | 32 to 64 KB per core | about 1 ns |
| L2 cache | 512 KB per core | a few ns |
| L3 cache | 32 MB (your 3600X) | about 10 ns |
| RAM | 16 to 32 GB | about 80 ns |
| SSD | 1 TB | about 100 microseconds |

## Locality

Caches work because programs have **locality**:

- **Temporal**: something used now will be used again soon (a loop counter).
- **Spatial**: things near it will be used soon (the next array element).

A cache loads a whole **line** (block), often 64 bytes, so walking an array in order is fast. Walking a 2D array column by column in C (which stores rows together) jumps across lines and can be many times slower.

## Direct-mapped caches

An address splits into **tag | index | offset**:

- offset bits = log2(line size): 64-byte lines need 6 bits;
- index bits = log2(number of lines): a 32 KB cache with 64-byte lines has 512 lines, so 9 bits;
- tag = the rest: 32 - 9 - 6 = 17 bits for 32-bit addresses.

The index picks the line; the stored tag says whether it's really the address you want (a **hit**) or another one (a **miss**). **Set-associative** caches let each index hold several lines to reduce clashes.

## Average memory access time

AMAT = hit time + miss rate x miss penalty. With a 1 ns hit, 5% misses and a 100 ns penalty: 1 + 0.05 x 100 = 6 ns.

## Check yourself

1. Why is looping over a C 2D array row by row faster than column by column?
2. With 32-byte lines and 1024 lines, how many offset and index bits?
3. Work out the AMAT for a 2 ns hit, 10% misses, 50 ns penalty.
