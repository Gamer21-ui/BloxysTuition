The C library reads and writes files through `FILE *` streams.

| Function | Use |
|---|---|
| `fopen(path, "r")` / `"w"` / `"a"` | open; returns `NULL` on failure |
| `fgets(buf, size, f)` | read one line (keeps the `'\n'`), returns `NULL` at end of file |
| `sscanf(buf, fmt, ...)` | pull values out of a line you already read; returns how many it filled |
| `fprintf(f, fmt, ...)` | formatted write |
| `fclose(f)` | flush and close |

Prefer `fgets` + `sscanf` over `fscanf` directly: if a line is bad, you can skip just that line.

~~~c
#include <stdio.h>
#include <string.h>

/* Counts lines and the longest line in a file. */
int main(int argc, char *argv[])
{
    char line[256];
    FILE *f;
    int count = 0;
    size_t longest = 0;

    if (argc != 2) {
        fprintf(stderr, "usage: %s file\n", argv[0]);
        return 1;
    }
    f = fopen(argv[1], "r");
    if (f == NULL) {
        perror(argv[1]);
        return 1;
    }
    while (fgets(line, sizeof line, f) != NULL) {
        size_t len = strlen(line);
        if (len > 0 && line[len - 1] == '\n') {
            line[--len] = '\0';
        }
        if (len > longest) {
            longest = len;
        }
        count++;
    }
    fclose(f);
    printf("%d lines, longest %lu characters\n", count, (unsigned long) longest);
    return 0;
}
~~~

## Errors

- `perror("msg")` prints your message plus the reason from `errno` (like *No such file or directory*).
- Errors go to `stderr`, results to `stdout`, so a user can redirect them separately.

## Buffering (it matters in USP)

`stdout` to a terminal is **line buffered**; to a file or pipe it's **fully buffered**. So `printf` without `\n` may not appear yet, and output written before a `fork()` can be printed twice (both processes have a copy of the buffer). Call `fflush(stdout)` before `fork`.

## Check yourself

1. Why is `fgets` safer than `gets` (which doesn't exist any more)?
2. `sscanf(line, "%d,%d", &a, &b)` returned 1. What does that tell you?
3. Why might a line printed before `fork()` show up twice in a file?
