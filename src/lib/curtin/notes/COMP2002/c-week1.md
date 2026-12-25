Week 1 of the break plan runs **Monday 28 December 2026 to Saturday 2 January 2027**, with Sunday 3 January as a rest day that never breaks your streak. Each day is about 2 hours: a main C block of about 1 h 40 and 20 minutes of maths. By Saturday you should write C that compiles clean with `gcc -Wall -ansi -pedantic` and be able to explain every pointer in it.

The problems are hint-only. Each one you solve without hints is worth the most XP. A hint costs a little, and each wrong try costs a little more, so work it out on paper before you type an answer. You get 6 tries a day per problem.

## Before Monday (10 minutes)

- Check you have `gcc`, `make`, `gdb` and `valgrind`: `gcc --version`, `valgrind --version`. On your Bazzite PC, a Fedora toolbox or distrobox container is the easy place to install them.
- Make a GitHub repo called `curtin-c` for the week's code. Build problems ask for a link to your commit.

## Monday 28 Dec: strict C

| Time | Do |
|---|---|
| 0:00 to 0:20 | Read the **Strict ANSI C** note. Make `~/curtin/c` with `hello.c` and a two-line Makefile |
| 0:20 to 0:40 | **Which line breaks C89?** and **Integer division into a double**, on paper first |
| 0:40 to 1:40 | **Warning hunt** (build): type it in as it is, then fix one warning at a time |
| 1:40 to 2:00 | Maths: **Index laws** and **Fractional powers** (read **Break maths** first) |

Done means: your `warn-after.c` compiles with zero warnings and your note explains each one.

## Tuesday 29 Dec: pointers

| Time | Do |
|---|---|
| 0:00 to 0:25 | Read **Pointers, arrays and sizeof** |
| 0:25 to 0:55 | Print the addresses of three locals with `%p`, draw them on paper as boxes in memory |
| 0:55 to 1:40 | **sizeof a pointer**, **sizeof an array**, **Trace the pointers** |
| 1:40 to 2:00 | Maths: **log base 2** and learn 2^1 to 2^10 by heart |

Done means: you can say, without notes, why `sizeof` gives a different answer for `char *s` and `char t[]`.

## Wednesday 30 Dec: pointer arithmetic

| Time | Do |
|---|---|
| 0:00 to 0:20 | **Pointer arithmetic** and **Subtracting pointers** |
| 0:20 to 1:40 | **Array tools with no square brackets** (build): sum, reverse, find_max |
| 1:40 to 2:00 | Maths: **Adding logs** and **A log of a power** |

Done means: `p + 1` and `q - p` are counted in elements, not bytes, and you can explain why.

## Thursday 31 Dec: strings by hand

| Time | Do |
|---|---|
| 0:00 to 0:20 | Read **Strings by hand** |
| 0:20 to 0:30 | **sizeof vs strlen** |
| 0:30 to 1:40 | **Your own string library** (build): my_strlen, my_strcpy, my_strcmp, my_strdup |
| 1:40 to 2:00 | Maths: **Change of base** (the one day you need a calculator) |

Done means: every function passes the tests with `""`, `"a"` and `"hello"`. It's New Year's Eve, so this is a good day to start early.

## Friday 1 Jan: malloc, free and valgrind

New Year's Day. If the day is busy, do it on Saturday or Sunday: a session done up to 2 days late still gets full XP.

| Time | Do |
|---|---|
| 0:00 to 0:20 | Read **malloc, free and valgrind** |
| 0:20 to 0:40 | **How much leaks?** and **Find the use after free**, on paper first, then check both by running them under valgrind |
| 0:40 to 1:40 | Start **A linked list with no leaks** (build). It carries on into week 2, so aim for create, push_front and print today |
| 1:40 to 2:00 | Maths: **Binary search steps** |

Done means: you can read a valgrind report and point at the line it blames.

## Saturday 2 Jan: review and mini exam

| Time | Do |
|---|---|
| 0:00 to 0:15 | From memory, write 10 things you learned this week, then check them against the notes |
| 0:15 to 1:00 | **Week 1 mini exam: join** (build), 45 minutes, notes closed |
| 1:00 to 1:40 | Fix what the exam showed up, then redo, without hints, any problem you used hints on |
| 1:40 to 2:00 | Maths: **Solve for x**, then 5 index or log questions of your own |

Done means: your week's code is pushed to `curtin-c` and every build has its note.

## Sunday 3 Jan: rest

Nothing is due and your streak is safe. If you want to, catch up Friday's session (still full XP today) or read ahead to **Structs and function pointers** for week 2.

## The week on one line each

| Day | C | Maths |
|---|---|---|
| Mon 28 Dec | strict C, warning hunt | index laws |
| Tue 29 Dec | pointers, sizeof | log base 2 |
| Wed 30 Dec | pointer arithmetic, array tools | log laws |
| Thu 31 Dec | strings, your own string library | change of base |
| Fri 1 Jan | malloc, valgrind, start the linked list | binary search |
| Sat 2 Jan | review, mini exam | solving with indices |

## Check yourself at the end of the week

1. What does `-ansi -pedantic` stop you from writing that newer C allows? Name three things.
2. Draw memory for `char *s = "hi"; char t[] = "hi";` and say which one you can change.
3. Why is `malloc(strlen(s))` a bug, and what will valgrind say about it?
