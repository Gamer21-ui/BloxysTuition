A **signal** is a tiny message from the kernel (or another process) to a process: *you were interrupted*, *your child ended*, *you touched bad memory*.

| Signal | Sent when | Default |
|---|---|---|
| `SIGINT` | Ctrl-C in the terminal | end the process |
| `SIGTERM` | `kill pid` | end the process |
| `SIGKILL` | `kill -9 pid` | end it, can't be stopped |
| `SIGSTOP` | `kill -STOP pid` | pause it, can't be stopped |
| `SIGCHLD` | a child ended or stopped | ignored |
| `SIGSEGV` | invalid memory access | end + core dump |
| `SIGPIPE` | writing to a pipe nobody reads | end the process |

A process can **catch** most signals (run a handler), **ignore** them, or leave the default. `SIGKILL` and `SIGSTOP` can never be caught or ignored, so the system can always stop a runaway process.

## Catching a signal with sigaction

`sigaction` is the reliable, portable way (the old `signal()` behaves differently on different systems).

~~~c
#define _POSIX_C_SOURCE 200112L
#include <stdio.h>
#include <string.h>
#include <signal.h>
#include <unistd.h>

static volatile sig_atomic_t got_int = 0;

/* Keep handlers tiny: set a flag, do the work in the main loop. */
static void on_int(int sig)
{
    (void) sig;
    got_int = 1;
}

int main(void)
{
    struct sigaction sa;
    int i;

    memset(&sa, 0, sizeof sa);
    sa.sa_handler = on_int;
    sigemptyset(&sa.sa_mask);
    if (sigaction(SIGINT, &sa, NULL) == -1) {
        perror("sigaction");
        return 1;
    }
    for (i = 0; i < 10 && !got_int; i++) {
        printf("working %d (press Ctrl-C)\n", i);
        sleep(1);
    }
    if (got_int) {
        printf("caught Ctrl-C, cleaning up\n");
    }
    return 0;
}
~~~

## Why handlers must stay small

A signal can arrive in the middle of any line, even inside `printf` or `malloc`. Calling those again from the handler can corrupt their internal state. Only **async-signal-safe** functions are allowed in a handler (`write` is, `printf` isn't). The standard pattern: set a `volatile sig_atomic_t` flag and check it in your main loop.

## In your shell

- The shell itself should ignore `SIGINT` (or catch it) so Ctrl-C doesn't kill it.
- Before `exec`, the child resets `SIGINT` to the default, so Ctrl-C stops the running command.
- Background jobs: catch `SIGCHLD` or call `waitpid(-1, &status, WNOHANG)` in the loop to reap finished children.

## Check yourself

1. Which two signals can't be caught?
2. Why is `printf` unsafe inside a signal handler?
3. How does a shell make Ctrl-C stop the command but not itself?
