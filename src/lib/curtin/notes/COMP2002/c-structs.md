A `struct` groups related values into one type. With `typedef` you can give it a short name.

~~~c
#include <stdio.h>
#include <string.h>

typedef struct {
    char name[40];
    int mark;
} Student;

/* Takes a pointer so the struct isn't copied, and const so it can't change it. */
void print_student(const Student *s)
{
    printf("%-10s %3d\n", s->name, s->mark);
}

int main(void)
{
    Student s;

    strcpy(s.name, "Fun");
    s.mark = 99;
    print_student(&s);
    return 0;
}
~~~

- Use `.` on a struct and `->` on a pointer to a struct. `p->mark` is short for `(*p).mark`.
- Pass big structs by pointer. Passing by value copies the whole thing.

## Self-referencing structs (linked lists)

A node has to name its own type before the `typedef` finishes, so give the struct a tag:

~~~c
typedef struct Node {
    char *data;
    struct Node *next;
} Node;
~~~

## Function pointers

A function's name is also a pointer to its code. `qsort` uses this: you give it a compare function.

~~~c
#include <stdio.h>
#include <stdlib.h>

/* qsort compare: returns <0, 0 or >0. Highest first. */
static int by_mark_desc(const void *a, const void *b)
{
    const int *x = (const int *) a;
    const int *y = (const int *) b;
    return *y - *x;
}

int main(void)
{
    int marks[5] = {78, 99, 80, 65, 91};
    int i;

    qsort(marks, 5, sizeof(int), by_mark_desc);
    for (i = 0; i < 5; i++) {
        printf("%d ", marks[i]);
    }
    printf("\n");
    return 0;
}
~~~

Function pointers also show up in `pthread_create` (the function a thread runs) and `signal` handlers, so they matter for OS too.

## Check yourself

1. When do you write `s.mark` and when `s->mark`?
2. Why does a linked list node need `struct Node` inside it instead of `Node`?
3. What does the compare function for `qsort` return to sort lowest first?
