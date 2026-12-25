# Quick notes
**AS Level Computer Science (9618) · Chapter 5: System software**

**Must-know definitions**

- **Memory management**: allocates memory to programs, keeps processes apart so one cannot overwrite another, and uses virtual memory (paging) when RAM is full.
- **Process management**: schedules processes so the CPU is shared, and handles interrupts and priorities (multitasking).
- **File management**: names, stores and organises files in folders, and controls access permissions.
- **Hardware management**: communicates with peripherals using **device drivers**, and handles input/output and buffers.
- **Dynamic Link Library (DLL)**: library code loaded and linked when the program **runs**, not copied into the executable.

**Common mistakes**

- Saying "a compiler finds all errors". It reports **syntax** errors; logic errors still need testing.
- Saying defragmentation "frees up space". It **rearranges** file fragments so they are **contiguous**, which speeds up access. It does not add free space.
- DLL drawback missed: if the DLL is missing, changed or a different version, the program may **crash or fail to run**.

**Exam technique**

- For every utility, give **what it does + why that helps**.
- Compiler vs interpreter questions are about **when**: interpreter while developing (errors shown line by line, quick to test changes), compiler to distribute (fast executable, source code hidden, no translator needed by users).
