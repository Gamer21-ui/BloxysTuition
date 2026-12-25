For the kernel, a process is a **PCB** (process control block): a record it keeps for every process.

A PCB holds:

- the PID and the parent's PID;
- the **state** (below);
- saved CPU registers, including the program counter (where it was up to);
- memory information (its page table);
- open files (the file descriptor table);
- scheduling information (priority, time used).

## The five states

~~~
 new --> ready <--> running --> terminated
           ^           |
           |           v
           +------ waiting (blocked)
~~~

- **ready**: could run, waiting for a CPU;
- **running**: on a CPU now;
- **waiting**: blocked on something slow (disk, keyboard, a child, a lock);
- a timer interrupt moves running back to ready; finishing I/O moves waiting to ready.

## Context switch

Switching the CPU from process A to B: save A's registers into its PCB, load B's from B's PCB. It's pure overhead (no useful work happens), which is why a scheduler can't switch too often.

## Process trees

Every process (except the first) has a parent. `fork` builds a tree; run `pstree -p` to see yours. Remember from USP: a dead child stays a **zombie** until its parent waits for it.

## fork puzzles

To count processes, draw the tree. At each `fork()` every existing process at that line splits in two. Watch out for `&&` and `||`: in the child `fork()` returns 0 (false), so `fork() && x` skips `x` in the child.

## Check yourself

1. What does the kernel save in the PCB during a context switch?
2. A process calls `read` on the keyboard. Which state is it in until you type?
3. Why is switching too often bad?
