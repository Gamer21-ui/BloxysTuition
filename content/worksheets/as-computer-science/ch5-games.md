# Game plans (tutor only)
**AS Level Computer Science (9618) · Chapter 5: System software**

## OS Juggler
**Idea:** The player is the operating system of a busy phone. Apps, key presses and downloads arrive and must be given memory, CPU time and a driver.

**How it plays:** Requests fall into a queue. The player drags each into a memory block (without overlapping another app), gives it a CPU time slice, and routes device requests to the right driver. A crashed app happens when memory is overwritten. Interrupt cards jump the queue if their priority is higher.

**Teaches:** 5.1 (memory, process, hardware management, interrupts)

## Translator Duel
**Idea:** The same buggy program is run through a compiler lane and an interpreter lane side by side, so students see when and how each one reports errors and runs.

**How it plays:** Students predict which lane stops first, at which line, and which produces a file to send to a customer. Then they pick IDE tools (breakpoint, watch window, single step) from a toolbelt to find a hidden logic error in as few moves as possible.

**Teaches:** 5.2 (compiler vs interpreter, IDE debugging features)
