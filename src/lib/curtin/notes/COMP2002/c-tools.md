## Makefiles

`make` rebuilds only what changed. A rule is a target, its dependencies, and the commands (each command line starts with a **tab**).

~~~
CC = gcc
CFLAGS = -Wall -ansi -pedantic -g
OBJ = main.o list.o

prog: $(OBJ)
	$(CC) $(CFLAGS) -o prog $(OBJ)

main.o: main.c list.h
	$(CC) $(CFLAGS) -c main.c

list.o: list.c list.h
	$(CC) $(CFLAGS) -c list.c

clean:
	rm -f prog $(OBJ)
~~~

List the headers as dependencies: when `list.h` changes, both `.o` files rebuild. Forget one and you get strange bugs from stale object files.

## gdb in ten commands

| Command | Does |
|---|---|
| `gdb ./prog` | start |
| `break main` / `break list.c:42` | stop there |
| `run arg1 arg2` | run with arguments |
| `next` / `step` | next line / step into a function |
| `print x` / `print *p` / `print arr[3]` | show a value |
| `bt` | backtrace: which functions called which |
| `watch total` | stop whenever `total` changes |
| `info locals` | every local variable |
| `continue` | run to the next breakpoint |
| `quit` | leave |

When a program crashes with a segmentation fault, run it in gdb, then `bt` shows the exact line and how it got there.

## valgrind

`valgrind --leak-check=full --track-origins=yes ./prog` finds leaks, reads past the end of arrays, use after free and uninitialised values. Clean output looks like *All heap blocks were freed -- no leaks are possible* and *ERROR SUMMARY: 0 errors*.

## A debugging routine

1. Make it fail the same way every time (same input).
2. Read the first error message only, top to bottom.
3. Form a guess, check it with `print` or a breakpoint, not by changing random code.
4. Fix one thing, rerun.

## Check yourself

1. Why does each object file list the header as a dependency?
2. Which gdb command shows the chain of calls that led to a crash?
3. What does *definitely lost: 16 bytes in 1 blocks* mean?
