A **semaphore** is an integer counter with two atomic operations:

- **wait** (also called P or down): if the value is above 0, subtract 1 and carry on; otherwise sleep until it is.
- **post** (also called V, signal or up): add 1, waking a sleeper if there is one.

| Kind | Starts at | Used for |
|---|---|---|
| binary semaphore | 1 | a lock (like a mutex) |
| counting semaphore | N | N identical resources (N buffer slots, N printers) |
| signalling semaphore | 0 | "wait until the other thread says go" |

## Bounded buffer with semaphores

~~~
sem_t empty;  /* starts at SIZE: free slots   */
sem_t full;   /* starts at 0: filled slots     */
sem_t mutex;  /* starts at 1: guards the array */

producer:  sem_wait(&empty); sem_wait(&mutex); put; sem_post(&mutex); sem_post(&full);
consumer:  sem_wait(&full);  sem_wait(&mutex); take; sem_post(&mutex); sem_post(&empty);
~~~

Order matters: if the producer took `mutex` before `empty` and the buffer was full, it would sleep holding the lock and the consumer could never get in. That's a deadlock.

## POSIX calls

`sem_init(&s, 0, value)`, `sem_wait(&s)`, `sem_post(&s)`, `sem_destroy(&s)` from `<semaphore.h>`, compiled with `-pthread`.

## Mutex vs semaphore

A mutex has an **owner**: only the thread that locked it should unlock it. A semaphore has no owner: any thread can post. That makes semaphores right for signalling between threads, and a mutex clearer for plain locking.

## Classic problems to know

- **Bounded buffer** (above).
- **Readers-writers**: many readers at once, but a writer alone. Watch for writer starvation.
- **Dining philosophers**: five philosophers, five forks, each needs two. The naive version deadlocks.

## Check yourself

1. What are the starting values of `empty`, `full` and `mutex` in the bounded buffer?
2. Why must the producer wait on `empty` before `mutex`?
3. Why is a semaphore, not a mutex, good for "thread B waits until thread A says go"?
