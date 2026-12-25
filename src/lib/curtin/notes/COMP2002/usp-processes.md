A **process** is a running program: its code, its memory, its open files and a process ID (PID). Unix makes new processes in two steps, and a shell is just a loop around them.

## fork: copy me

`fork()` makes a copy of the calling process. Both carry on from the same line. The only difference is the return value:

- in the **child**, `fork()` returns `0`;
- in the **parent**, it returns the child's PID;
- on failure it returns `-1` (no child).

## exec: become something else

`execvp(file, argv)` replaces the current program with another one. If it works, it **never returns**: the old code is gone. So any line after `execvp` only runs if it failed.

## wait: collect the child

`waitpid(pid, &status, 0)` pauses the parent until the child ends, then fills `status`. Read it with the macros, not directly.

~~~c
#define _POSIX_C_SOURCE 200112L
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/wait.h>

/* Runs "ls -l" in a child and reports how it ended. */
int main(void)
{
    pid_t pid;
    int status;
    char *args[3];

    args[0] = "ls";
    args[1] = "-l";
    args[2] = NULL;              /* argv must end with NULL */

    pid = fork();
    if (pid == -1) {
        perror("fork");
        return 1;
    }
    if (pid == 0) {
        execvp(args[0], args);
        perror("execvp");        /* only reached if exec failed */
        exit(127);
    }
    if (waitpid(pid, &status, 0) == -1) {
        perror("waitpid");
        return 1;
    }
    if (WIFEXITED(status)) {
        printf("child exited with %d\n", WEXITSTATUS(status));
    }
    return 0;
}
~~~

## Zombies and orphans

- A child that has ended but hasn't been waited for is a **zombie**: it keeps its PID and exit status so the parent can collect them. Too many zombies and you run out of PIDs.
- A child whose parent ends first is an **orphan**; it is adopted by `init` (PID 1, `systemd` on most Linux), which waits for it.

## Why fork then exec, and not one call?

Between `fork` and `exec`, the child can change its own setup without touching the parent: redirect output with `dup2`, close files, change directory, set signal handling. That gap is exactly where a shell does redirection and pipes.

## Check yourself

1. What does `fork()` return in the child, the parent, and on failure?
2. Why must the child call `exit` after a failed `execvp`?
3. What is a zombie, and how does the parent get rid of it?
