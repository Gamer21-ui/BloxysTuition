# Quick notes
**AS Level Computer Science (9618) · Chapter 9: Algorithm design and problem-solving**

**Must-know definitions**

- **Abstraction**: removing unnecessary details so that only the information needed to solve the problem is kept.
- **Decomposition**: breaking a complex problem into smaller sub-problems that are easier to solve.
- **Stepwise refinement**: breaking each step of an algorithm down into more detailed steps, repeatedly, until each step can be written as program code.
- **Identifier table**: lists each identifier with its data type and what it is used for. Write one before coding.

**Common mistakes**

- Starting a running maximum at 0 when values could be negative. Start it at the **first value** or a value below the lowest possible.
- Validation loops that ask once and never repeat: use REPEAT ... UNTIL valid, or a WHILE that re-inputs.
- Outputting inside the loop when the question wants one result at the end.
- Using = for assignment. In Cambridge pseudocode assignment is ←, and = is a comparison.

**Exam technique**

- Before writing: list **inputs, processes, outputs**. Then list the small jobs: input and validate, loop, decisions, totals, output.
- Use meaningful identifiers and indent every block.
- Check with a quick trace using one **normal**, one **boundary** and one **invalid** value.
- In "find the errors" questions, give the **line number, the error and the correction**.
