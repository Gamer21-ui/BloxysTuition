# Answer scheme
**AS Level Computer Science (9618) · Chapter 5: System software**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Describe [4 marks]
*P1 style, syllabus 5.1*

Describe how an operating system carries out memory management and process management.

**Mark points**

- Memory management, max 2: allocates memory to each program/process / keeps track of which memory is free and in use / protects processes so one cannot access another's memory / uses virtual memory or paging when RAM is full / frees memory when a program closes
- Process management, max 2: schedules processes to share the processor (multitasking) / decides the order and priority in which processes run / handles interrupts / allocates resources to processes and manages their states (running, ready, blocked)

**Model answer**

**Memory management**

- **Allocates** memory to each program and keeps track of which parts are **free** and **in use**.
- **Protects** each process's memory so one program cannot overwrite another, and uses **virtual memory** when RAM is full.

**Process management**

- **Schedules** processes so they share processor time, allowing **multitasking**.
- Uses **priorities** and handles **interrupts** to decide which process runs next.

## 2. Explain [3 marks]
*P1 style, syllabus 5.1*

Explain how disk defragmentation software can improve the performance of a computer with a magnetic hard disk.

**Mark points**

- 1 mark: over time files are split into fragments stored in non-contiguous sectors / free space becomes scattered
- 1 mark: defragmentation moves the fragments so each file is stored in contiguous sectors / groups free space together
- 1 mark: the read/write head moves less to read a file, so files are opened faster

**Model answer**

- As files are saved, deleted and edited, a file becomes split into **fragments** stored in **non-contiguous** sectors around the disk.
- Defragmentation **rearranges** the data so each file's parts are stored **contiguously**, and gathers the free space together.
- The **read/write head** then needs to **move less** to read a whole file, so files **load faster**.

## 3. Explain [4 marks]
*P1 style, syllabus 5.1*

> A school app uses a Dynamic Link Library (DLL) to draw charts.

Explain one benefit and one drawback of using a DLL rather than including the chart code in the app.

**Mark points**

- Benefit, max 2: the executable file is smaller / the DLL is loaded into memory only when needed / one copy can be shared by several programs at the same time, saving memory / the DLL can be updated without recompiling the app / code is already written and tested
- Drawback, max 2: the app depends on the DLL being present, so it fails if it is missing / if the DLL is updated or replaced with a different version, it may no longer be compatible and the app could crash / the programmer has no control over changes to it

**Model answer**

**Benefit**

- The chart code is not copied into the app, so the **executable is smaller**.
- The DLL is only **loaded when it is needed** and **one copy can be shared** by several programs, which **saves memory**.

**Drawback**

- The app **depends on the DLL** being on the computer. If it is **missing or replaced by an incompatible version**, the app may **fail to run or crash**, and the app's programmer has no control over that change.

## 4. Explain [4 marks]
*P1 style, syllabus 5.2*

> Leena is writing a high-level program for a fishing co-operative in Mahebourg. She will sell the finished program to other co-operatives.

Explain why Leena should use an interpreter while she is developing the program, and a compiler when she distributes it.

**Mark points**

- Interpreter, max 2: translates and runs one statement at a time / stops at the error line so it is easier to find and fix errors / changes can be tested straight away without compiling the whole program
- Compiler, max 2: produces an executable file that runs without the translator / executable runs faster as it is already translated / source code is not given to customers so it cannot easily be copied or changed

**Model answer**

**While developing (interpreter)**

- An interpreter translates and runs the program **one statement at a time** and **stops at the line with the error**, so Leena can find and fix errors easily.
- She can **test a change straight away** without translating the whole program again.

**When distributing (compiler)**

- A compiler produces an **executable file**, so the co-operatives can run it **without needing the translator**, and it **runs faster**.
- The **source code is not distributed**, so customers cannot easily **copy or change** her code.

## 5. Describe [6 marks]
*P1 style, syllabus 5.2*

> Leena is writing a high-level program for a fishing co-operative in Mahebourg. She will sell the finished program to other co-operatives.

Describe three features of an Integrated Development Environment (IDE) that help Leena to find and correct errors in her program.

**Mark points**

- 1 mark for each feature named, 1 mark for how it helps, max 3 features:
- Dynamic syntax checking: underlines/highlights syntax errors as code is typed, so they are fixed before running
- Breakpoints: stop the program at a chosen line so values can be inspected at that point
- Single stepping: runs the program one line at a time so the programmer can follow the path taken
- Variable/expression report window (watch window): shows the values of variables as the program runs, so the point where a value goes wrong can be found
- Context-sensitive prompts: suggest valid keywords/identifiers as code is typed, reducing typing errors
- Type checking / identifying undeclared variables

**Model answer**

1. **Dynamic syntax checking**: syntax errors are **highlighted as Leena types**, so she can fix them before the program is even run.
2. **Breakpoints**: she can **stop the program at a chosen line** and look at the state of the program at that point, to narrow down where a logic error happens.
3. **Variables/expressions report window** (used with **single stepping**): the program is run **one line at a time** while the window shows the **current values of variables**, so she can see the exact line where a value becomes wrong.
