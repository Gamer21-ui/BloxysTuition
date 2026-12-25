# Answer scheme
**AS Level Computer Science (9618) · Chapter 4: Processor fundamentals**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Describe [4 marks]
*P1 style, syllabus 4.1*

Describe the fetch stage of the fetch-execute cycle. You may use register transfer notation.

**Mark points**

- 1 mark: the address in the PC is copied to the MAR (MAR ← [PC])
- 1 mark: the PC is incremented (PC ← [PC] + 1)
- 1 mark: the instruction at the address in the MAR is copied into the MDR, using the address and data buses (MDR ← [[MAR]])
- 1 mark: the contents of the MDR are copied into the CIR (CIR ← [MDR])

**Model answer**

1. **MAR ← [PC]**: the address of the next instruction is copied from the **PC** to the **MAR**.
2. **PC ← [PC] + 1**: the PC is **incremented** so it points to the following instruction.
3. **MDR ← [[MAR]]**: the address is sent along the **address bus**, and the instruction stored at that address is copied along the **data bus** into the **MDR**.
4. **CIR ← [MDR]**: the instruction is copied into the **CIR**, ready to be decoded.

## 2. Explain [4 marks]
*P1 style, syllabus 4.1*

Explain how two factors can affect the performance of a computer system.

**Mark points**

- 1 mark for the factor, 1 mark for the explanation, max 2 factors:
- Clock speed: a higher clock speed means more fetch-execute cycles per second
- Number of cores: each core can process instructions at the same time (in parallel), so more work is done if the program can be split
- Cache size: larger cache holds more frequently used instructions/data, so fewer slower accesses to main memory
- Data bus width: a wider data bus transfers more bits in each operation
- Address bus width: a wider address bus can address more memory locations

**Model answer**

- **Clock speed**: a higher clock speed means **more fetch-execute cycles per second**, so instructions are processed faster.
- **Cache size**: a larger cache can hold **more frequently used instructions and data** close to the processor, so it needs **fewer accesses to slower main memory**.

## 3. Describe [5 marks]
*P1 style, syllabus 4.1*

> While a user is typing a report, the printer runs out of paper and sends an interrupt.

Describe how the processor handles this interrupt.

**Mark points**

- 1 mark: the processor checks for interrupts at the end of each fetch-execute cycle
- 1 mark: the priority of the interrupt is compared with the current task / handled if higher priority
- 1 mark: the contents of the registers (including the PC) are saved, e.g. on a stack
- 1 mark: the address of the correct Interrupt Service Routine (ISR) is loaded into the PC
- 1 mark: the ISR is executed (e.g. displays 'printer out of paper')
- 1 mark: the saved register contents are restored and the original task continues
- Max 5

**Model answer**

1. At the **end of each fetch-execute cycle**, the processor **checks** whether an interrupt has been received.
2. The interrupt's **priority** is compared with the current task. The printer interrupt is handled if it has a **higher priority**.
3. The current contents of the **registers**, including the **PC**, are **saved on a stack** so the report can be resumed later.
4. The address of the **Interrupt Service Routine (ISR)** for this interrupt is loaded into the **PC**.
5. The **ISR runs**, for example showing an "out of paper" message.
6. The saved register values are **restored** from the stack and the processor **carries on** with the user's task.

## 4. Complete [6 marks]
*P1 style, syllabus 4.2*

> Part of the processor's instruction set:
> 
> | Instruction | Explanation |
> |---|---|
> | LDM #n | Load the number n into ACC |
> | LDD <address> | Load the contents of the given address into ACC |
> | STO <address> | Store the contents of ACC at the given address |
> | ADD <address> | Add the contents of the given address to ACC |
> | DEC ACC | Subtract 1 from ACC |
> | CMP #n | Compare the contents of ACC with the number n |
> | JPN <address> | Following a compare, jump to the address if the compare was False |
> | END | Return control to the operating system |
> 
> A program is stored in memory:
> 
> | Address | Instruction |
> |---|---|
> | 200 | LDM #0 |
> | 201 | STO 302 |
> | 202 | LDD 302 |
> | 203 | ADD 300 |
> | 204 | STO 302 |
> | 205 | LDD 301 |
> | 206 | DEC ACC |
> | 207 | STO 301 |
> | 208 | CMP #0 |
> | 209 | JPN 202 |
> | 210 | END |
> 
> Before the program runs, address 300 contains 5, address 301 contains 3 and address 302 contains 0.

(a) Trace the program. Use a trace table with the columns: Instruction address, ACC, 300, 301, 302. [5]
(b) State the purpose of the program. [1]

**Mark points**

- (a) 1 mark: 302 set to 0 and first total 5 stored in 302
- (a) 1 mark: 301 decremented to 2 and jump back to 202
- (a) 1 mark: 302 becomes 10 and 301 becomes 1
- (a) 1 mark: 302 becomes 15 and 301 becomes 0
- (a) 1 mark: no jump after the final compare, program ends at 210 with 302 = 15
- (b) 1 mark: multiplies the value in 300 by the value in 301 (by repeated addition) and stores the result in 302

**Model answer**

**Thinking first:** 302 is a running total. Each loop adds [300] to it, then counts 301 down by 1. The loop stops when 301 reaches 0.

**(a)** (only changed values are written)

| Address | ACC | 300 | 301 | 302 |
|---|---|---|---|---|
| | | 5 | 3 | 0 |
| 200 | 0 | | | |
| 201 | | | | 0 |
| 202 | 0 | | | |
| 203 | 5 | | | |
| 204 | | | | 5 |
| 205 | 3 | | | |
| 206 | 2 | | | |
| 207 | | | 2 | |
| 208, 209 | | | | |
| 202 | 5 | | | |
| 203 | 10 | | | |
| 204 | | | | 10 |
| 205 | 2 | | | |
| 206 | 1 | | | |
| 207 | | | 1 | |
| 208, 209 | | | | |
| 202 | 10 | | | |
| 203 | 15 | | | |
| 204 | | | | 15 |
| 205 | 1 | | | |
| 206 | 0 | | | |
| 207 | | | 0 | |
| 208, 209 | | | | |
| 210 | | | | |

At 208 the first two times, ACC is 2 then 1, so the compare with 0 is False and JPN jumps back to 202. The third time ACC is 0, the compare is True, so there is no jump and the program reaches END.

**(b)** It **multiplies** the value at address 300 by the value at address 301 using **repeated addition**, and stores the result (15) at address **302**.

## 5. Write [4 marks]
*P1 style, syllabus 4.3*

> A smart home in Moka stores the on/off state of 8 lights in one byte at address 500. A 1 means the light is on. The bit with place value 8 controls the kitchen light.

(a) Write assembly language instructions to switch on the kitchen light without changing any other light. Use LDD, STO and one bitwise instruction with a binary mask. [3]
(b) The value 00010110 is logically shifted left by 2 places (LSL #2). Give the result and explain its effect on the denary value. [1]

**Mark points**

- (a) 1 mark: LDD 500
- (a) 1 mark: OR B00001000
- (a) 1 mark: STO 500
- (b) 1 mark: 01011000; the value is multiplied by 4 (22 becomes 88)

**Model answer**

**(a)** To **set** one bit to 1 and leave the rest alone, use **OR** with a mask that has a 1 only in that position (place value 8).

    LDD 500         // load the light states into ACC
    OR B00001000    // set the kitchen bit to 1, others unchanged
    STO 500         // store the new states

Why OR: x OR 0 = x (unchanged), x OR 1 = 1 (switched on).

**(b)** 00010110 shifted left 2 places gives **01011000**. Each left shift multiplies by 2, so two shifts multiply by **4**: 22 becomes **88**.
