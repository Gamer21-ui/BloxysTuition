# Quick notes
**O Level Computer Science (2210) · Chapter 4: Software**

**Must-know definitions**

- **Layers**: applications run **on** the operating system, the OS runs **on** the firmware, and the firmware runs **on** the hardware.
- **Firmware**: software stored in non-volatile memory (ROM) that controls the hardware and loads the OS (the bootloader).
- **Interrupt**: a signal sent from a device or from software to the processor, asking for the processor's attention.
- **ISR (interrupt service routine)**: the code that handles one particular interrupt.
- **Assembly language**: a low-level language that uses mnemonics (such as LDA, ADD); it is turned into machine code by an **assembler**.

**Common mistakes**

- Saying an interrupt stops the computer. The current task is **paused and its state saved**, then **resumed**.
- Forgetting **priority**: a higher-priority interrupt is handled first; a lower one waits.
- Saying a compiler "runs" the program. It **translates** it into an executable file, which is run later.
- Calling an IDE a language. It is a **program** that helps you write code.

**Exam technique**

- Interrupt sequence: signal -> checked at the end of the FDE cycle -> priority checked -> state saved -> ISR runs -> state restored -> task resumes.
- Compiler vs interpreter: link each point to a person. Programmer while testing = interpreter (stops at the error line). Customer = compiled executable (no source code given away, no translator needed).
- IDE features: name the feature **and** say how it helps, for one mark each.
