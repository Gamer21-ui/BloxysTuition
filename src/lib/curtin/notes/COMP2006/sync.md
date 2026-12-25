When two threads update shared data at the same time, the result can depend on timing. That's a **race condition**.

## Why counter++ isn't safe

`counter++` is really three steps: load counter into a register, add 1, store it back. If two threads both load 5, both add 1 and both store 6, one increment is lost.

~~~c
#define _POSIX_C_SOURCE 200112L
#include <stdio.h>
#include <pthread.h>

static long counter = 0;
static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;

static void *add(void *arg)
{
    long i;
    (void) arg;
    for (i = 0; i < 1000000L; i++) {
        pthread_mutex_lock(&lock);      /* critical section starts */
        counter++;
        pthread_mutex_unlock(&lock);    /* and ends */
    }
    return NULL;
}

int main(void)
{
    pthread_t a, b;

    pthread_create(&a, NULL, add, NULL);
    pthread_create(&b, NULL, add, NULL);
    pthread_join(a, NULL);
    pthread_join(b, NULL);
    printf("counter = %ld (expected 2000000)\n", counter);
    return 0;
}
~~~

Remove the lock and unlock lines and run it a few times: the total is usually lower, and different each run.

## The critical-section problem

A **critical section** is code that touches shared data. A correct solution needs:

1. **Mutual exclusion**: one thread inside at a time.
2. **Progress**: if nobody is inside, someone who wants in gets in.
3. **Bounded waiting**: nobody waits forever.

A **mutex** (mutual exclusion lock) gives you the first one. Keep critical sections short: while one thread holds the lock, the others wait.

## Atomic hardware help

Locks are built on special CPU instructions that read and change memory in one unbreakable step, like **test-and-set** or **compare-and-swap**. You won't write them in this unit, but you should know why a lock can't be built from plain `if (!locked) locked = 1;` (two threads can both see `locked == 0`).

## Check yourself

1. Explain, step by step, how two `counter++` calls can lose an update.
2. What are the three requirements of a critical-section solution?
3. Why is `if (!locked) locked = 1;` not a lock?
