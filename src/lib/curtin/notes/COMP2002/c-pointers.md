A pointer is a variable that holds a memory address. Almost every bug in systems programming comes back to knowing **what a pointer points to, and who owns that memory**.

## The two operators

- `&x` gives the address of `x`.
- `*p` follows the pointer to the thing it points at.

~~~c
#include <stdio.h>

int main(void)
{
    int x = 5;
    int *p = &x;

    *p = 9;              /* changes x through the pointer */
    printf("x = %d, at %p\n", x, (void *) p);
    return 0;
}
~~~

## Arrays decay to pointers

In most expressions, an array's name turns into a pointer to its first element. So `a[i]` is defined as `*(a + i)`, and `p + 1` moves forward **one element** (not one byte): the compiler multiplies by `sizeof(*p)`.

That's why passing an array to a function really passes a pointer, and the function can't know the array's length. Always pass the length too.

## sizeof: array vs pointer

`sizeof` is worked out at compile time from the **type**:

- `char t[] = "hi";` has type `char[3]` (two letters and the `'\0'`), so `sizeof(t)` is 3.
- `char *s = "hi";` has type `char *`, so `sizeof(s)` is the size of a pointer (8 on 64-bit Linux), whatever it points to.
- Inside a function that takes `char t[]`, `t` is really a `char *`, so `sizeof` gives 8 there. A classic trap.

## Strings

A C string is an array of `char` ending in `'\0'`. String literals like `"hello"` live in read-only memory, so `char *s = "hello"; s[0] = 'H';` can crash. `char s[] = "hello";` makes a writable copy on the stack.

## Pointers to pointers

`char **argv` is a pointer to the first of several `char *`. You'll use `**` whenever a function needs to **change a pointer** owned by its caller, for example to remove the head of a linked list.

## Check yourself

1. If `int *p` holds address 1000 and an int is 4 bytes, what address does `p + 3` hold?
2. Why does a function that takes an array also need its length?
3. What's the difference between `char *s = "abc"` and `char s[] = "abc"`?
