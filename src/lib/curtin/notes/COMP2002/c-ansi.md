Your Unix units compile with `gcc -Wall -ansi -pedantic`. That means **C89/C90**: the C from 1989, with GCC told to complain about anything newer. Code that works on your laptop can still lose marks if it isn't strict.

## What -ansi -pedantic rejects

| Not allowed | Write this instead |
|---|---|
| `// comment` | `/* comment */` |
| `for (int i = 0; ...)` | declare `int i;` at the top of the block, then `for (i = 0; ...)` |
| declaring a variable after a statement | all declarations first, then code |
| `bool`, `true`, `false` | `int` with 0 and 1 (or your own `#define TRUE 1`) |
| `long long` | `long` (or think about whether you need it) |
| variable-length arrays `int a[n];` | `malloc(n * sizeof(int))` |
| `snprintf`, `strdup` (not in C89) | write your own, or use `sprintf` carefully with a big enough buffer |

## Unix functions and feature macros

With `-ansi`, the C library hides everything that isn't plain C89, including POSIX functions like `sigaction`, `kill` or `fileno`. To get them back, define a feature macro **before any #include**:

~~~c
#define _POSIX_C_SOURCE 200112L
#include <stdio.h>
#include <signal.h>
~~~

That line says "I'm writing POSIX 2001 code" and the headers show the POSIX declarations again. If you see *implicit declaration of function* for a Unix call, this is almost always why.

## A clean starting file

~~~c
#include <stdio.h>
#include <stdlib.h>

/* Prints its arguments, one per line. */
int main(int argc, char *argv[])
{
    int i;

    for (i = 0; i < argc; i++) {
        printf("%d: %s\n", i, argv[i]);
    }
    return EXIT_SUCCESS;
}
~~~

## Warnings are errors you haven't met yet

Treat every warning as a bug. `-Wall` catches things like an unused variable, a missing `return`, or `printf("%d", some_long)`. A useful habit: add `-Werror` while practising, so a warning stops the build.

## Check yourself

1. Why does `for (int i = 0; i < n; i++)` fail under `-ansi`?
2. You get *implicit declaration of function 'kill'*. What do you add, and where?
3. Rewrite `bool done = false;` for C89.
