# Quick notes
**AS Level Computer Science (9618) · Chapter 11: Programming**

**Must-know definitions**

- **Parameter passed by value (BYVAL)**: a copy of the value is passed; changes inside the subroutine do not affect the original variable.
- **Parameter passed by reference (BYREF)**: the address of the variable is passed; changes inside the subroutine change the original.
- **Function**: a subroutine that **returns a single value** and is used in an expression. **Procedure**: called as a statement with CALL; may return values through BYREF parameters.
- **Local variable**: declared inside a subroutine and only accessible there. **Global variable**: accessible from anywhere in the program.

**Common mistakes**

- Forgetting that MID(S, x, y) starts at position **x** and takes **y** characters, and that positions start at 1.
- Comparing a number read from a file as text. Use STR_TO_NUM before doing arithmetic.
- Calling a procedure inside an expression, or using CALL with a function.
- Missing ENDIF, ENDWHILE, NEXT or ENDPROCEDURE: every block must close.

**Exam technique**

- Useful built-ins: LENGTH, LEFT, RIGHT, MID, MOD(a, b) (remainder), DIV(a, b) (whole-number division), INT, RAND, NUM_TO_STR, STR_TO_NUM, and & to join strings.
- Splitting "BK07,3": find the comma position with a loop, take LEFT up to it, and RIGHT for the rest.
- Choose loops by the situation: count known = FOR; must run at least once = REPEAT; may run zero times = WHILE.
