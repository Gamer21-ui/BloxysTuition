# o-computer-science chapter 10: answer scheme
**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.
1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

## 1. Identify [2] (P2, 10)
Identify the logic gate described by each statement:
(a) The output is 1 only when the two inputs are different. [1]
(b) The output is 1 only when both inputs are 0. [1]

**Mark points**
- 1 mark: (a) XOR
- 1 mark: (b) NOR

**Model answer**
- **(a) XOR**: 0,1 and 1,0 give 1; 0,0 and 1,1 give 0.
- **(b) NOR**: it is OR followed by NOT, so it gives 1 only when nothing is on (0,0).

## 2. Complete [4] (P2, 10)
Complete the truth table for the logic expression X = (A AND B) OR NOT C

**Mark points**
- 4 marks: all 8 output values correct (X = 1, 0, 1, 0, 1, 0, 1, 1 for inputs 000 to 111)
- 3 marks: 6 or 7 outputs correct
- 2 marks: 4 or 5 outputs correct
- 1 mark: 2 or 3 outputs correct

**Model answer**
Work out each bracket in its own column first, then combine with OR.

| A | B | C | A AND B | NOT C | X |
|---|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 1 | 1 |
| 0 | 0 | 1 | 0 | 0 | 0 |
| 0 | 1 | 0 | 0 | 1 | 1 |
| 0 | 1 | 1 | 0 | 0 | 0 |
| 1 | 0 | 0 | 0 | 1 | 1 |
| 1 | 0 | 1 | 0 | 0 | 0 |
| 1 | 1 | 0 | 1 | 1 | 1 |
| 1 | 1 | 1 | 1 | 0 | 1 |

Sense check: whenever C is 0, NOT C is 1 so X must be 1. Rows 1, 3, 5 and 7 agree.

## 3. Write / Describe [6] (P2, 10)
(a) Write a logic expression for this system. [3]
(b) Describe the logic circuit for your expression, naming each gate and its inputs. [3]

**Mark points**
- (a) 1 mark: T AND NOT W
- (a) 1 mark: H AND T
- (a) 1 mark: both parts joined with OR: X = (T AND NOT W) OR (H AND T)
- (b) 1 mark: a NOT gate with input W
- (b) 1 mark: one AND gate with inputs T and NOT W, and a second AND gate with inputs H and T
- (b) 1 mark: an OR gate taking the outputs of both AND gates, giving output X
- Accept equivalent correct expressions and circuits

**Model answer**
**(a)** Turn each condition into a bracket:
- "temperature too high and window not open" -> (T AND NOT W)
- "humidity too high and temperature too high" -> (H AND T)
- The word joining them is "or".

**X = (T AND NOT W) OR (H AND T)**

**(b)**
- Input **W** goes into a **NOT** gate.
- **AND gate 1** has inputs **T** and the output of the NOT gate.
- **AND gate 2** has inputs **H** and **T**.
- The outputs of both AND gates go into an **OR** gate, whose output is **X**.

## 4. Write / Complete [6] (P2, 10)
(a) Write the logic expression for this circuit. [2]
(b) Complete the truth table for the circuit. [4]

**Mark points**
- (a) 1 mark: (A NAND B) and (B XOR C) both correct
- (a) 1 mark: joined by NOR: X = (A NAND B) NOR (B XOR C)
- (b) 4 marks: all 8 outputs correct (X = 0, 0, 0, 0, 0, 0, 0, 1 for inputs 000 to 111)
- (b) 3 marks: 6 or 7 correct; 2 marks: 4 or 5 correct; 1 mark: 2 or 3 correct

**Model answer**
**(a)** **X = (A NAND B) NOR (B XOR C)**

**(b)** Let P = A NAND B and Q = B XOR C. NOR gives 1 **only when both P and Q are 0**.

| A | B | C | P | Q | X |
|---|---|---|---|---|---|
| 0 | 0 | 0 | 1 | 0 | 0 |
| 0 | 0 | 1 | 1 | 1 | 0 |
| 0 | 1 | 0 | 1 | 1 | 0 |
| 0 | 1 | 1 | 1 | 0 | 0 |
| 1 | 0 | 0 | 1 | 0 | 0 |
| 1 | 0 | 1 | 1 | 1 | 0 |
| 1 | 1 | 0 | 0 | 1 | 0 |
| 1 | 1 | 1 | 0 | 0 | 1 |

P is 0 only when A and B are both 1 (last two rows). Of those, Q is 0 only when B and C are the same, which is row 111. So X = 1 only for A = 1, B = 1, C = 1.
