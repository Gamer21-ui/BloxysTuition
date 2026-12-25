A **deadlock** is a set of threads each waiting for something another one holds, so none can ever continue.

## The four conditions (Coffman)

A deadlock needs **all four** at once:

1. **Mutual exclusion**: a resource can be held by only one thread.
2. **Hold and wait**: a thread holds one resource while waiting for another.
3. **No preemption**: you can't take a resource away from a thread.
4. **Circular wait**: A waits for B, B waits for C, ..., and someone waits for A.

Break any one and deadlock is impossible.

## Handling it

| Approach | How |
|---|---|
| **Prevention** | break a condition by design. Most practical: **lock ordering**, always take locks in one global order, which makes circular wait impossible. |
| **Avoidance** | only grant a request if the system stays in a **safe state**: the **Banker's algorithm**. |
| **Detection and recovery** | let it happen, find cycles in a wait-for graph, kill or roll back a thread. |
| **Ignore it** | the "ostrich" approach most desktop OSes take for applications. |

## Banker's algorithm in short

For each process you know: what it holds (**allocation**), the most it could ask for (**max**), and so **need = max - allocation**. With the free resources (**available**):

1. Find a process whose need fits in available.
2. Pretend it finishes: add its allocation back to available.
3. Repeat. If every process can finish this way, the state is **safe**, and that order is a **safe sequence**.

## Deadlock in two mutexes

~~~
thread 1: lock(A); lock(B); ...
thread 2: lock(B); lock(A); ...
~~~

If thread 1 gets A and thread 2 gets B at the same moment, both wait forever. Fix: both lock A first, then B.

## Check yourself

1. Name the four conditions.
2. Which condition does a global lock order break?
3. What does "safe state" mean in the Banker's algorithm?
