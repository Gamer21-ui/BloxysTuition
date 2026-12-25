# Answer scheme
**O Level Computer Science (2210) · Chapter 4: Software**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Describe [4 marks]
*P1 style, syllabus 4.1*

Describe four functions of an operating system.

**Mark points**

- 1 mark per function described, max 4:
- Managing files: creating, naming, saving, moving and deleting files and folders
- Managing memory: allocating RAM to programs and moving data in and out of memory
- Managing peripherals and drivers: communicating with input and output devices
- Managing multitasking: sharing processor time between programs
- Providing a user interface (e.g. GUI or command line)
- Providing security: user accounts and passwords / access rights
- Handling interrupts
- Managing users / providing platform for applications to run

**Model answer**

- **File management**: lets the user create, save, rename, move and delete files and folders.
- **Memory management**: decides which part of RAM each running program uses, and moves data in and out of memory.
- **Peripheral management**: uses **drivers** to communicate with devices such as printers and keyboards.
- **Security**: controls **user accounts and passwords** so only allowed users can log in and open files.

## 2. Describe [5 marks]
*P1 style, syllabus 4.1*

> Rohan is typing an essay in a word processor. While he types, the printer runs out of paper.

Describe how the interrupt from the printer is handled.

**Mark points**

- 1 mark: the printer sends an interrupt signal to the processor
- 1 mark: the processor checks for interrupts at the end of each FDE cycle
- 1 mark: the priority of the interrupt is checked / it is handled if higher priority than the current task
- 1 mark: the current task (word processor) is paused and its state / register contents are saved
- 1 mark: the interrupt service routine (ISR) for the printer is run, e.g. an 'out of paper' message is displayed
- 1 mark: when the ISR is finished the saved state is restored / reloaded
- 1 mark: the word processor continues from where it stopped
- Max 5

**Model answer**

- The printer sends an **interrupt signal** to the processor.
- At the **end of the current fetch-decode-execute cycle**, the processor checks for interrupts and compares the interrupt's **priority** with the current task.
- The word processor is **paused** and its **state (register contents) is saved**.
- The **interrupt service routine** for the printer runs, for example showing "Printer out of paper".
- The saved state is **restored** and the word processor **resumes** exactly where Rohan left off.

## 3. Explain [4 marks]
*P1 style, syllabus 4.2*

> Mélanie is writing a booking app for a dive centre in Grand Baie. She uses an interpreter while she writes and tests the app, and a compiler when it is finished and ready to sell.

Explain why she uses each translator at these stages.

**Mark points**

- Interpreter, max 2:
- 1 mark: translates and runs the code one line at a time
- 1 mark: stops at the line with an error, so she can find and fix errors quickly / see partial results
- 1 mark: no need to translate the whole program again after each small change
- Compiler, max 2:
- 1 mark: produces an executable file, so customers can run it without a translator
- 1 mark: the source code is not given to customers / cannot easily be copied or changed
- 1 mark: the compiled program runs faster

**Model answer**

**While testing (interpreter)**

- An interpreter translates and runs the code **one line at a time** and **stops at the line with an error**, so Mélanie can see exactly where the problem is and fix it straight away.

**When finished (compiler)**

- A compiler translates the whole program into an **executable file**, so the dive centre can run the app **without needing a translator**.
- Customers get the executable, **not the source code**, so her code cannot easily be copied or changed, and the compiled program also **runs faster**.

## 4. Give / State [3 marks]
*P1 style, syllabus 4.2*

> A programmer writes the control program for a microwave oven's embedded system in assembly language.

(a) Give two reasons why assembly language might be chosen for this program. [2]
(b) State the type of translator needed for assembly language. [1]

**Mark points**

- (a) 1 mark per reason, max 2:
- Allows direct control / manipulation of the hardware (e.g. specific registers or memory locations)
- Code can be written to be very efficient / run fast
- Uses less memory, which suits an embedded system with limited memory
- Can use special machine-dependent instructions of that processor
- (b) 1 mark: assembler

**Model answer**

**(a)**

- Assembly allows **direct manipulation of the hardware**, such as specific memory locations used to control the heater and timer.
- The code can be made **very efficient**, using **little memory**, which suits an embedded system with limited memory.

**(b)** An **assembler**.

## 5. Describe [6 marks]
*P1 style, syllabus 4.2*

Describe three features of an integrated development environment (IDE) and explain how each one helps a programmer.

**Mark points**

- 1 mark for each feature named, 1 mark for how it helps, max 3 features (6 marks):
- Code editor: lets code be typed and edited in one place, with line numbers
- Run-time environment: lets the program be run and tested inside the IDE / see outputs
- Translator (compiler/interpreter) built in: program can be translated and run without other software
- Error diagnostics: highlights or reports errors and where they are, so they are found quickly
- Auto-completion: suggests the rest of keywords/identifiers, saving time and reducing spelling errors
- Auto-correction: fixes simple mistakes in keywords automatically
- Prettyprint: colour-codes keywords and indents code, making it easier to read and spot errors

**Model answer**

- **Error diagnostics**: the IDE highlights errors and shows the **line** they are on, so the programmer **finds and fixes errors faster**.
- **Auto-completion**: as the programmer types, the IDE **suggests** the rest of a keyword or variable name, which **saves time** and stops spelling mistakes in identifiers.
- **Prettyprint**: keywords are **colour-coded** and code is **indented** automatically, so the code is **easier to read** and missing ENDIFs or wrong nesting stand out.
