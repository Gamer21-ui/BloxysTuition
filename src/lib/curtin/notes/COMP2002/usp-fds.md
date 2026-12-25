Under the C library's `FILE *`, Unix gives each process a table of **file descriptors**: small integers that stand for open files, pipes, terminals and sockets.

| fd | Name | Usually |
|---|---|---|
| 0 | standard input | the keyboard |
| 1 | standard output | the terminal |
| 2 | standard error | the terminal |

New descriptors take the **lowest free number**.

## The system calls

~~~c
#include <stdio.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>

/* Writes a line to log.txt using system calls only (no FILE*). */
int main(void)
{
    const char *msg = "hello from write()\n";
    int fd = open("log.txt", O_WRONLY | O_CREAT | O_APPEND, 0644);

    if (fd == -1) {
        perror("open");
        return 1;
    }
    if (write(fd, msg, strlen(msg)) == -1) {
        perror("write");
    }
    close(fd);
    return 0;
}
~~~

- `open` flags: `O_RDONLY`, `O_WRONLY`, `O_RDWR`, plus `O_CREAT` (make it), `O_TRUNC` (empty it), `O_APPEND` (add to the end). The third argument (like `0644`) is the permission for a new file.
- `read` and `write` move raw bytes and return how many they moved (maybe fewer than asked), `0` from `read` means end of file, `-1` means error.

## Redirection with dup2

`dup2(oldfd, newfd)` makes `newfd` point at the same open file as `oldfd` (closing whatever `newfd` was first). This is how a shell does `cmd > out.txt`:

1. `fork`.
2. In the child: `fd = open("out.txt", O_WRONLY | O_CREAT | O_TRUNC, 0644);`
3. `dup2(fd, 1);` now standard output goes to the file.
4. `close(fd);` the extra descriptor isn't needed.
5. `execvp(...)`: the new program inherits descriptor 1 and writes to the file without knowing.

File descriptors survive `exec`, which is the whole trick.

## Check yourself

1. After `close(0)`, which number does the next `open` return?
2. Why can the child close `fd` after `dup2(fd, 1)`?
3. What does a `read` that returns 0 mean?
