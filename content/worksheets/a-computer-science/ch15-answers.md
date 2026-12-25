# Answer scheme
**A Level Computer Science (9618) · Chapter 15: Hardware and virtual machines**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Describe [4 marks]
*P3 style, syllabus 15.1*

Describe four differences between RISC and CISC processors.

**Mark points**

- 1 mark each, max 4. Must be a comparison (both sides or clearly implied):
- RISC has fewer, simpler instructions; CISC has many, more complex instructions
- RISC instructions are fixed length; CISC are variable length
- RISC instructions take one clock cycle (mostly); CISC instructions may take many cycles
- RISC has more general-purpose registers; CISC has fewer
- RISC is easier to pipeline; CISC is harder to pipeline
- RISC uses fewer addressing modes; CISC has many addressing modes
- RISC puts more work on the compiler / programs need more instructions; CISC programs need fewer instructions
- RISC is hard-wired control; CISC often uses microprogrammed control

**Model answer**

| RISC | CISC |
|---|---|
| A **small set of simple** instructions | A **large set of complex** instructions |
| **Fixed-length** instructions | **Variable-length** instructions |
| Most instructions take **one clock cycle** | Instructions can take **several cycles** |
| **Easy to pipeline** | **Harder to pipeline** |

(Other valid points: RISC has more registers, fewer addressing modes, and needs more instructions per program.)

## 2. Explain [5 marks]
*P3 style, syllabus 15.1*

> A RISC processor uses a five-stage pipeline: Instruction Fetch, Instruction Decode, Operand Fetch, Execute, Write Result. Each stage takes one clock cycle.

(a) Calculate how many clock cycles are needed to complete 6 instructions with and without pipelining. Assume no stalls. [2]
(b) Explain what happens to the pipeline when an interrupt occurs. [3]

**Mark points**

- (a) 1 mark: without pipelining 5 x 6 = 30 cycles
- 1 mark: with pipelining 5 + (6 - 1) = 10 cycles
- (b) Max 3 from:
- 1 mark: the processor finishes the instruction(s) currently being executed / instructions in early stages are flushed (discarded)
- 1 mark: register contents / program counter are saved (on the stack)
- 1 mark: the interrupt service routine is fetched into the pipeline and executed
- 1 mark: afterwards registers are restored and the flushed instructions are fetched again

**Model answer**

**(a)** Without pipelining each instruction uses all 5 stages before the next starts: 5 x 6 = **30 cycles**.
With pipelining the first instruction takes 5 cycles to fill the pipeline, then one finishes each cycle: 5 + (6 - 1) = **10 cycles**.

**(b)** When an interrupt arrives, the instructions already in the later stages are allowed to finish and the instructions in the earlier stages are **flushed** from the pipeline. The **register contents and program counter are saved** so the current program can resume. The **interrupt service routine** is then fetched into the pipeline and run. When it ends the saved values are restored and the flushed instructions are fetched again.

## 3. Explain [4 marks]
*P3 style, syllabus 15.1*

> CodeLagoon, a software company in Ebène, tests its new app on three different operating systems. It uses one powerful server running virtual machines instead of buying three computers.

Explain two benefits and two drawbacks to CodeLagoon of using virtual machines.

**Mark points**

- Benefits, 1 mark each, max 2:
- Several different guest OSs can run on one physical computer, saving hardware cost/space
- Each VM is isolated, so a crash or virus in the app being tested does not affect the host or other VMs
- A VM can be saved / snapshotted and reset to a clean state quickly for repeated testing
- Drawbacks, 1 mark each, max 2:
- Performance is slower than on real hardware because the hypervisor manages/translates instructions
- The host needs a lot of memory and processing power / resources are shared between VMs
- Some hardware behaviour cannot be emulated exactly, so test results may differ from a real machine
- Must refer to the testing scenario for full marks

**Model answer**

**Benefits**

1. CodeLagoon can run **all three operating systems as guests on one physical server**, so it does not pay for and maintain three computers.
2. Each VM is **isolated**: if the app crashes or corrupts a test OS, the host and the other VMs are unaffected, and the VM can be **reset from a snapshot** for the next test.

**Drawbacks**

1. The app runs **more slowly** in a VM because the hypervisor sits between the guest OS and the hardware, so speed tests may not match a real device.
2. The server needs **a lot of RAM and processing power** because the VMs share its resources; running all three at once may slow every test.

## 4. Simplify [4 marks]
*P3 style, syllabus 15.2*

Use Boolean algebra to simplify the expression X = A.B + A.¬B + ¬A.B. Show your working and name the law used at each step.

**Mark points**

- 1 mark: A.B + A.¬B = A.(B + ¬B) (distributive law / factorising)
- 1 mark: = A.1 = A (inverse then identity)
- 1 mark: A + ¬A.B = (A + ¬A).(A + B) (distributive law)
- 1 mark: = 1.(A + B) = A + B (inverse then identity)
- Accept other valid routes, e.g. A + ¬A.B = A + B quoted as a known redundancy rule, if each step is correct

**Model answer**

Thinking path: look for two terms that share a factor. A.B and A.¬B both contain A.

    X = A.B + A.¬B + ¬A.B
      = A.(B + ¬B) + ¬A.B         distributive law
      = A.1 + ¬A.B                inverse law (B + ¬B = 1)
      = A + ¬A.B                  identity law (A.1 = A)
      = (A + ¬A).(A + B)          distributive law (OR over AND)
      = 1.(A + B)                 inverse law
      = A + B                     identity law

Check with a truth table: X is 0 only when A = 0 and B = 0, which is exactly A + B.

## 5. Complete [7 marks]
*P3 style, syllabus 15.2*

> A logic circuit has four inputs A, B, C and D. The output X is 1 only for these input combinations (written ABCD):
> 0000, 0010, 1000, 1010, 1100, 1101, 1110, 1111

(a) Write the unsimplified sum-of-products expression for X (first three terms are enough to show the method, then complete it). [2]
(b) Complete a Karnaugh map for X. [2]
(c) Draw loops around the groups and write the simplified expression for X. [3]

**Mark points**

- (a) 1 mark: correct form, e.g. ¬A.¬B.¬C.¬D + ¬A.¬B.C.¬D + A.¬B.¬C.¬D ...
- 1 mark: all eight terms correct
- (b) 1 mark: Gray-code labels 00, 01, 11, 10 on both axes
- 1 mark: all 1s and 0s in the correct cells
- (c) 1 mark: group of four corners
- 1 mark: group of four for the row AB = 11
- 1 mark: X = ¬B.¬D + A.B

**Model answer**

**(a)** One AND term per row where X = 1 (a 0 becomes a NOT):
X = ¬A.¬B.¬C.¬D + ¬A.¬B.C.¬D + A.¬B.¬C.¬D + A.¬B.C.¬D + A.B.¬C.¬D + A.B.¬C.D + A.B.C.¬D + A.B.C.D

**(b)** Rows are AB, columns are CD, both in Gray code:

| AB/CD | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| **00** | 1 | 0 | 0 | 1 |
| **01** | 0 | 0 | 0 | 0 |
| **11** | 1 | 1 | 1 | 1 |
| **10** | 1 | 0 | 0 | 1 |

**(c)** Groups:

- The **whole row AB = 11** is a group of four. A = 1 and B = 1 never change, C and D do, so this gives **A.B**.
- The **four corners** are a group of four because the map wraps round top to bottom and left to right. In all four, B = 0 and D = 0, so this gives **¬B.¬D**.

**X = ¬B.¬D + A.B**

Check: 1100 is in the AB group, 0010 is a corner, 0101 is in neither, so X = 0, which matches the table.
