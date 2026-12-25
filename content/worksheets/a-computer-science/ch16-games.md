# Game plans (tutor only)
**A Level Computer Science (9618) · Chapter 16: System software**

## Scheduler Showdown
**Idea:** Students are the OS scheduler, dragging processes from a ready queue onto a single CPU while timers tick.

**How it plays:** Processes appear with burst times and sometimes request I/O (they turn grey and move to Blocked until a disk light finishes). Each round names an algorithm (FCFS, SJF, round robin, SRT) and the game checks every move against it. At the end it shows average waiting time, so students compare algorithms on the same workload.

**Teaches:** 16.1

## RPN Plate Stack
**Idea:** A cafeteria plate stack where numbers are plates and operators eat the top two plates and put back one.

**How it plays:** An RPN expression scrolls in symbol by symbol. Students tap 'push' or the operator, and must pick which plate is the left operand. Level 2 gives an infix expression and asks them to build the RPN first by dragging tokens, then run it on the stack.

**Teaches:** 16.2
