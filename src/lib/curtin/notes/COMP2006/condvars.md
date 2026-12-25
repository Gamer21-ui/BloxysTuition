A mutex stops two threads being inside at once. A **condition variable** lets a thread **sleep until something is true**, without burning the CPU checking over and over.

## The bounded buffer (producer / consumer)

Producers put items into a fixed-size buffer; consumers take them out. A producer must wait while the buffer is **full**; a consumer while it's **empty**.

~~~
pthread_mutex_lock(&m);
while (count == SIZE)                 /* while, not if */
    pthread_cond_wait(&not_full, &m); /* releases m while asleep, takes it back on waking */
buf[in] = item; in = (in + 1) % SIZE; count++;
pthread_cond_signal(&not_empty);
pthread_mutex_unlock(&m);
~~~

The consumer is the mirror image: wait while `count == 0`, take an item, signal `not_full`.

## Why while and not if

When a waiting thread wakes up, the condition may be false again:

- another thread may have got there first and taken the item;
- POSIX allows **spurious wakeups** (waking with no signal at all).

So always re-check the condition in a `while` loop after `pthread_cond_wait` returns.

## signal vs broadcast

- `pthread_cond_signal` wakes at least one waiter.
- `pthread_cond_broadcast` wakes them all (useful when several could now continue, or at shutdown).

## Monitors

A **monitor** is the idea of bundling the shared data, its mutex and its condition variables together so the data can only be reached through functions that lock properly. Java's `synchronized` methods and `wait`/`notify` are a monitor built into a language.

## Check yourself

1. What does `pthread_cond_wait` do with the mutex while the thread sleeps?
2. Give two reasons the condition must be checked in a `while`.
3. When would you use broadcast instead of signal?
