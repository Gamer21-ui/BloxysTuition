"It feels slow" isn't a measurement. Performance work is a loop: **measure, find the hot spot, change one thing, measure again**.

## Timing

~~~c
#include <stdio.h>
#include <time.h>

/* Times a loop with clock() (CPU time used by this process). */
int main(void)
{
    clock_t start, end;
    long i, sum = 0;

    start = clock();
    for (i = 0; i < 100000000L; i++) {
        sum += i % 7;
    }
    end = clock();
    printf("sum %ld in %.3f s\n", sum, (double) (end - start) / CLOCKS_PER_SEC);
    return 0;
}
~~~

From the shell: `time ./prog` shows **real** (wall clock), **user** (your code on the CPU) and **sys** (the kernel working for you) time. Lots of sys time usually means many system calls.

## Rules for fair benchmarks

- Run several times and report the median (the first run warms the caches).
- Change one thing at a time.
- Compile with the same flags (`-O2` vs no optimisation can be 5 to 10 times different).
- Watch out for the compiler deleting work whose result you never use.

## Profilers

- `gprof`: compile with `-pg`, run, then `gprof ./prog gmon.out` shows time per function.
- `perf stat ./prog`: cache misses, branch mispredictions, instructions per cycle.
- `valgrind --tool=callgrind`: exact counts, slow but detailed.

## Where time usually goes

1. The algorithm (O(n^2) vs O(n log n) beats any micro-tuning: your DSA unit).
2. Memory access patterns (cache misses: see Computer Systems).
3. System calls and I/O (reading a file one byte at a time with `read` is terribly slow; buffer it).

## Check yourself

1. What's the difference between real, user and sys time?
2. Why report the median of several runs?
3. Why is reading a file one byte per `read()` call slow?
