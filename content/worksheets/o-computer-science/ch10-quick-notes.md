# Quick notes
**O Level Computer Science (2210) · Chapter 10: Boolean logic**

**Must-know definitions**

- **NAND**: the output is 0 only when all inputs are 1 (it is AND followed by NOT).
- **NOR**: the output is 1 only when all inputs are 0 (it is OR followed by NOT).
- **XOR**: the output is 1 when the inputs are **different**.
- **Truth table**: shows the output for **every** possible combination of inputs. 3 inputs give 8 rows.
- **Logic expression**: the circuit written using AND, OR, NOT, NAND, NOR, XOR and brackets, for example X = (A AND B) OR NOT C.

**Common mistakes**

- Missing rows, or listing inputs in a random order. Always count in binary: 000, 001, 010, 011, 100, 101, 110, 111.
- Mixing up NOT (A AND B) with (NOT A) AND B. NOT before a bracket applies to the **whole bracket**.
- In word problems, mixing up "is not" (needs a NOT gate) with "is 0".
- Drawing gates with the wrong number of inputs: NOT has **one** input; in 2210 the others have two.

**Exam technique**

- Add a working column for each gate output (P, Q...), then work out X from them. It earns marks and stops slips.
- Word problems: underline each condition, write each one as a small bracket, then join them with the AND or OR in the sentence.
- When you describe or draw a circuit, follow the brackets in the expression: innermost brackets first, the final gate last.
