C has no string type. A "string" is just an array of `char` with a `'\0'` (a zero byte) after the last letter, and every string function works by walking forward until it finds that zero. Forget the zero and functions run off the end into memory you don't own.

## What's in memory

`char s[] = "hi";` makes 3 bytes on the stack: `'h'`, `'i'`, `'\0'`. `char s[20] = "hi";` makes 20 bytes: the same 3, then 17 more zeros. The array's size and the string's length are different things:

- `sizeof(s)` is the size of the array, decided when the program is compiled.
- `strlen(s)` counts characters at run time, up to but not including the `'\0'`.

## Walking a string with a pointer

The pattern behind nearly every string function: a pointer starts at the first character and moves until it points at `'\0'`. Here it counts how many times one character appears:

~~~c
#include <stdio.h>

int count_char(const char *s, char c)
{
    int n = 0;

    while (*s != '\0') {
        if (*s == c)
            n++;
        s++;
    }
    return n;
}

int main(void)
{
    printf("%d\n", count_char("mississippi", 's'));
    printf("%d\n", count_char("", 's'));
    return 0;
}
~~~

`const char *s` promises the function won't change the characters. Moving `s` itself is fine: it's a local copy of the pointer.

## The rules that cause most bugs

1. **Room for the zero.** A copy of a string of length n needs n + 1 bytes. `malloc(strlen(s))` is the classic off-by-one; valgrind reports it as an invalid write of size 1.
2. **Copy the zero too.** A copy loop that stops when it *reads* `'\0'` without *writing* it leaves the copy unterminated.
3. **Literals are read-only.** `char *s = "hello";` points at read-only memory, so writing `s[0]` can crash. Use `char s[] = "hello";` for a copy you can change.
4. **`==` compares addresses.** `if (a == b)` asks whether two pointers point at the same place, not whether the strings match. Compare contents with `strcmp` (or your own).
5. **Signed chars.** `char` may be signed, so a byte above 127 becomes negative. Real `strcmp` compares as `unsigned char`; do the same in your own.

## Testing string code

Always test with `""` (length 0), a one-letter string, and a normal one. Most string bugs only show on the empty string or at the very end.

## Check yourself

1. How many bytes does `char t[] = "Curtin";` take?
2. Why does `my_strdup` need `+ 1` in its malloc?
3. What does `"abc" == "abc"` compare, and why might it be true or false?
