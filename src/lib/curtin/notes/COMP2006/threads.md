A **thread** is a path of execution inside a process. Threads in one process **share** its memory (globals, heap) and open files, but each has its **own stack and registers**.

| | Processes | Threads |
|---|---|---|
| Memory | separate | shared |
| Creating | slower (`fork`) | faster |
| Talking | pipes, sockets | just use shared variables (carefully) |
| A crash | kills one process | kills the whole process |

## POSIX threads (pthreads)

~~~c
#define _POSIX_C_SOURCE 200112L
#include <stdio.h>
#include <pthread.h>

#define N 4

/* Each thread gets a pointer to its own number. */
static void *work(void *arg)
{
    int id = *(int *) arg;
    printf("thread %d running\n", id);
    return NULL;
}

int main(void)
{
    pthread_t t[N];
    int ids[N];
    int i;

    for (i = 0; i < N; i++) {
        ids[i] = i;                  /* one slot each, not a shared i */
        if (pthread_create(&t[i], NULL, work, &ids[i]) != 0) {
            fprintf(stderr, "pthread_create failed\n");
            return 1;
        }
    }
    for (i = 0; i < N; i++) {
        pthread_join(t[i], NULL);
    }
    return 0;
}
~~~

Compile with `gcc -Wall -ansi -pedantic -pthread`. The order of the lines changes from run to run: the scheduler decides.

A classic bug: passing `&i` to every thread. They all share the same `i`, which keeps changing in the loop, so threads see the wrong numbers. That's why each thread gets its own `ids[i]` here.

## Why threads

- Use several CPU cores for one job (split an array, sum the parts).
- Keep a program responsive: one thread waits on the network while another updates the screen.

## Check yourself

1. What do two threads of one process share, and what is private?
2. Why is passing `&i` to each `pthread_create` a bug?
3. What does `pthread_join` do?
