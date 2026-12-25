Memory in a C program lives in three main places:

| Where | What | Lifetime |
|---|---|---|
| **Stack** | local variables, function arguments | until the function returns |
| **Heap** | anything from `malloc`, `calloc`, `realloc` | until you `free` it |
| **Static / data** | globals, `static` locals, string literals | the whole program |

## Never return the address of a local

~~~c
int *bad(void) { int x = 3; return &x; }   /* x is gone after return */
~~~

The address points at stack memory that will be reused. Use the heap, or have the caller pass in where to put the result.

## malloc and free

~~~c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Returns a heap copy of s. The caller must free it. */
char *copy_string(const char *s)
{
    char *c = malloc(strlen(s) + 1);   /* +1 for the '\0' */

    if (c == NULL) {
        return NULL;
    }
    strcpy(c, s);
    return c;
}

int main(void)
{
    char *name = copy_string("Bloxy");

    if (name == NULL) {
        fprintf(stderr, "out of memory\n");
        return 1;
    }
    printf("%s\n", name);
    free(name);
    return 0;
}
~~~

Rules worth memorising:

1. Every `malloc` needs exactly one `free`. Decide who **owns** the memory and write it in a comment.
2. Always check for `NULL`.
3. After `free(p)`, `p` still holds the old address (a **dangling pointer**). Set it to `NULL` if it's used again.
4. `realloc` can move the block. Assign to a temporary first: `tmp = realloc(p, n); if (tmp != NULL) p = tmp;` so a failure doesn't lose the original.

## valgrind

Run `valgrind --leak-check=full ./prog`. It reports:

- **definitely lost**: memory you allocated and lost every pointer to (a leak);
- **invalid read/write**: you touched memory you don't own (off the end of an array, after free);
- **uninitialised value**: you used a variable before giving it a value.

Compile with `-g` so valgrind shows line numbers.

## Check yourself

1. Why is `malloc(strlen(s))` one byte short for a copy of `s`?
2. What's wrong with `p = realloc(p, n);`?
3. valgrind says *Invalid read of size 4* on the line after a loop. What's the most likely bug?
