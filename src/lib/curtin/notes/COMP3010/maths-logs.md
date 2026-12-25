The first week's maths is indices (powers) and logarithms. They matter in computing more than almost any other school topic: memory sizes are powers of 2, and the speed of binary search, balanced trees and good sorting algorithms is measured in logs. Machine learning uses them too (log loss, learning-rate scales). Twenty minutes a day, no calculator unless the question says so.

## Index laws

For the same base a:

| Law | Example |
|---|---|
| a^m x a^n = a^(m+n) | 3^2 x 3^4 = 3^6 |
| a^m / a^n = a^(m-n) | 5^7 / 5^5 = 5^2 = 25 |
| (a^m)^n = a^(mn) | (2^3)^2 = 2^6 = 64 |
| a^0 = 1 | 7^0 = 1 |
| a^(-n) = 1 / a^n | 2^(-3) = 1/8 |
| a^(1/n) = the nth root of a | 27^(1/3) = 3 |

A fractional power a^(m/n) means: take the nth root, then raise it to the power m. For example 16^(3/4) = (fourth root of 16)^3 = 2^3 = 8.

## Logs undo powers

log_b(x) asks **"b to what power gives x?"** So log10(1000) = 3 because 10^3 = 1000, and log2(32) = 5 because 2^5 = 32.

Know the powers of 2 up to 2^10 = 1024 by heart. Then 2^20 is about a million and 2^30 about a billion.

## Log laws

| Law | Example |
|---|---|
| log(a x b) = log a + log b | log2(4 x 8) = 2 + 3 = 5 |
| log(a / b) = log a - log b | log10(5000 / 5) = log10(1000) = 3 |
| log(a^n) = n x log a | log3(9^4) = 4 x 2 = 8 |
| log_b(b) = 1 and log_b(1) = 0 | |

## Change of base

Calculators have `ln` (base e) and `log` (base 10), not log2. Use log_b(x) = ln(x) / ln(b). For example log2(50) = ln 50 / ln 2 = 3.912 / 0.693 = 5.64. Check it: 2^5 = 32 and 2^6 = 64, so 5.64 is in the right place.

## Why binary search is "log n"

Each comparison throws away half of what's left. Starting with n items, after k comparisons there are about n / 2^k left. You're done when that reaches 1, so k is about log2(n). With 1000 items that's about 10 steps, and doubling the data adds only **one** more step. That's why log-time algorithms barely slow down as data grows.

## Check yourself

1. Simplify 4^3 x 4^(-1).
2. What is log2(1/4)?
3. A balanced binary tree holds 4000 keys. Roughly how many levels deep is it?
