# Answer scheme
**AS Level Computer Science (9618) · Chapter 3: Hardware**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Give [2 marks]
*P1 style, syllabus 3.1*

Give two differences between Static RAM (SRAM) and Dynamic RAM (DRAM).

**Mark points**

- 1 mark per difference, max 2:
- SRAM does not need refreshing, DRAM must be refreshed regularly
- SRAM uses flip-flops, DRAM uses capacitors (and transistors)
- SRAM has faster access times than DRAM
- DRAM is cheaper per bit / has higher storage density than SRAM
- SRAM is used for cache, DRAM for main memory

**Model answer**

1. SRAM **does not need refreshing**, but DRAM must be **refreshed** constantly because its capacitors leak charge.
2. SRAM is **faster** to access, but DRAM is **cheaper** and stores more data per chip, so SRAM is used for **cache** and DRAM for **main memory**.

## 2. Describe [4 marks]
*P1 style, syllabus 3.1*

Describe how data is written to and read from a magnetic hard disk drive.

**Mark points**

- 1 mark: data stored on platters coated with a magnetic material
- 1 mark: the platters spin (at high speed) on a spindle
- 1 mark: read/write heads on an actuator arm move across the surface to the correct track/sector
- 1 mark: writing: the head magnetises areas of the surface in one of two directions to represent 1 and 0
- 1 mark: reading: the head detects the direction of magnetisation of each area
- 1 mark: data is stored in concentric tracks divided into sectors
- Max 4

**Model answer**

- Data is stored on **platters** coated in a **magnetic material**, divided into concentric **tracks** and **sectors**.
- The platters **spin** at high speed and an **actuator arm** moves the **read/write head** to the correct track.
- **Writing**: the head **magnetises** tiny areas of the surface in one of **two directions**, one for 1 and one for 0.
- **Reading**: the head **detects the direction** of magnetisation of each area as it passes underneath and converts it back to bits.

## 3. Explain [6 marks]
*P1 style, syllabus 3.1*

> An anthurium farm in Curepipe uses a computer system to keep its greenhouse temperature between 22 and 26 degrees Celsius. It has a heater and a window motor that can open or close a vent.

Explain how the system uses sensors, a microprocessor and actuators to keep the temperature in the required range.

**Mark points**

- 1 mark: a temperature sensor measures the temperature (continuously / at regular intervals)
- 1 mark: the analogue reading is converted to digital (ADC) and sent to the microprocessor
- 1 mark: the microprocessor compares the reading with the stored values 22 and 26
- 1 mark: if below 22 the microprocessor sends a signal to switch the heater on / close the vent
- 1 mark: if above 26 it sends a signal to the actuator/motor to open the vent / switch the heater off
- 1 mark: signals to actuators may need converting digital to analogue (DAC)
- 1 mark: the process repeats continuously / feedback: the new temperature is read again so the outputs affect the inputs
- Max 6

**Model answer**

1. A **temperature sensor** in the greenhouse takes readings at regular intervals.
2. The analogue reading is converted to digital by an **ADC** and sent to the **microprocessor**.
3. The microprocessor **compares** the reading with the stored limits, **22** and **26**.
4. If it is **below 22**, it sends a signal to switch the **heater on** and to the **motor (actuator)** to **close the vent**.
5. If it is **above 26**, it switches the **heater off** and signals the motor to **open the vent**.
6. The changed temperature is measured again on the next reading: this is **feedback**, so the outputs affect the next inputs, and the loop **repeats continuously**.

## 4. Write [4 marks]
*P1 style, syllabus 3.2*

> A shop alarm, X, sounds when the door is open (A = 1) and the system is armed (B = 1), or when smoke is detected (C = 1).

(a) Write the logic expression for X. [1]
(b) Complete the truth table for X for all combinations of A, B and C. [3]

**Mark points**

- (a) 1 mark: X = (A AND B) OR C
- (b) 3 marks for all 8 rows correct, 2 marks for 6 or 7 correct, 1 mark for 4 or 5 correct
- Outputs in order 000 to 111: 0, 1, 0, 1, 0, 1, 1, 1

**Model answer**

**(a)** Each condition gets a letter: "door open AND armed" is A AND B, "or smoke" adds OR C.

**X = (A AND B) OR C**

**(b)** Add a working column for A AND B, then OR it with C.

| A | B | C | A AND B | X |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 0 | 1 |
| 0 | 1 | 0 | 0 | 0 |
| 0 | 1 | 1 | 0 | 1 |
| 1 | 0 | 0 | 0 | 0 |
| 1 | 0 | 1 | 0 | 1 |
| 1 | 1 | 0 | 1 | 1 |
| 1 | 1 | 1 | 1 | 1 |

## 5. Complete [4 marks]
*P1 style, syllabus 3.2*

A logic circuit is represented by the expression X = (NOT (A OR B)) XOR C. Complete the truth table for X.

**Mark points**

- Working column NOT (A OR B) is 1 only when A = 0 and B = 0
- 4 marks for all 8 output rows correct, 3 marks for 6 or 7, 2 marks for 4 or 5, 1 mark for 2 or 3
- Outputs in order 000 to 111: 1, 0, 0, 1, 0, 1, 0, 1

**Model answer**

Work from the inside of the brackets outwards.

1. A OR B is 1 unless both are 0.
2. NOT (A OR B) is therefore 1 **only** when A = 0 and B = 0.
3. XOR with C: the output is 1 when the two inputs are **different**.

| A | B | C | NOT (A OR B) | X |
|---|---|---|---|---|
| 0 | 0 | 0 | 1 | 1 |
| 0 | 0 | 1 | 1 | 0 |
| 0 | 1 | 0 | 0 | 0 |
| 0 | 1 | 1 | 0 | 1 |
| 1 | 0 | 0 | 0 | 0 |
| 1 | 0 | 1 | 0 | 1 |
| 1 | 1 | 0 | 0 | 0 |
| 1 | 1 | 1 | 0 | 1 |
