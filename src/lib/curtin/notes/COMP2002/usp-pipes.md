A **pipe** is a one-way channel inside the kernel: bytes written into one end come out of the other, in order.

~~~
int fds[2];
pipe(fds);   /* fds[0] = read end, fds[1] = write end */
~~~

Pipes are inherited across `fork`, so a parent can make a pipe, fork, and the two processes can talk.

~~~c
#define _POSIX_C_SOURCE 200112L
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/wait.h>

/* Parent sends a message to its child through a pipe. */
int main(void)
{
    int fds[2];
    pid_t pid;
    char buf[64];
    ssize_t n;
    const char *msg = "hi child";

    if (pipe(fds) == -1) {
        perror("pipe");
        return 1;
    }
    pid = fork();
    if (pid == -1) {
        perror("fork");
        return 1;
    }
    if (pid == 0) {
        close(fds[1]);                     /* child only reads */
        n = read(fds[0], buf, sizeof buf - 1);
        if (n > 0) {
            buf[n] = '\0';
            printf("child got: %s\n", buf);
        }
        close(fds[0]);
        return 0;
    }
    close(fds[0]);                         /* parent only writes */
    write(fds[1], msg, strlen(msg));
    close(fds[1]);                         /* tells the child: no more data */
    waitpid(pid, NULL, 0);
    return 0;
}
~~~

## The rule that bites everyone: close the ends you don't use

A reader only sees **end of file** when **every** write end is closed, in every process. If the parent keeps its write end open by mistake, a child like `wc` waits forever for more input. Likewise, a writer gets `SIGPIPE` if every read end is closed.

## How a shell runs a | b

1. `pipe(fds)`.
2. Fork child A: `dup2(fds[1], 1)`, close both originals, `exec a`.
3. Fork child B: `dup2(fds[0], 0)`, close both originals, `exec b`.
4. Parent: close both ends, wait for both children.

For `a | b | c` you need two pipes, and each middle process reads from one and writes to the next.

## Check yourself

1. Which end of `fds` do you read from?
2. Why does `wc` hang if the parent forgets to close the write end?
3. How many pipes does `a | b | c | d` need?
