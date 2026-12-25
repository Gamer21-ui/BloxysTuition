# Quick notes
**AS Level Computer Science (9618) · Chapter 4: Processor fundamentals**

**Must-know definitions**

- **Address bus**: unidirectional, carries addresses from the CPU to memory. With n lines it can address **2^n** locations.
- **Data bus**: bidirectional, carries data and instructions. A wider data bus moves more bits per transfer.
- **Control bus**: bidirectional, carries control and timing signals (e.g. memory read, memory write, clock, interrupt request).
- **Ports**: USB (many peripheral types, also supplies power), HDMI (digital video and audio), VGA (analogue video only).
- **Interrupt**: a signal from a device or program asking the processor for attention. Sources include hardware (printer out of paper), software (division by zero), timer and user (key press).

**Common mistakes**

- Writing "MAR holds the data". MAR holds an **address**; MDR holds the **data** or instruction.
- Saying "more cores always doubles speed". Not all programs can be split into parallel tasks.
- Mixing up LDM and LDD: LDM #n loads the **number** n; LDD n loads the **contents of address** n.

**Exam technique**

- RTN: square brackets mean "contents of". MDR ← [[MAR]] means "the contents of the address held in MAR".
- Assembly trace tables: write a new row only when a value **changes**, and follow every jump carefully.
- Numbers in the Cambridge instruction set: #n denary, Bn binary, &n hexadecimal.
