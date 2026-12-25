# Quick notes
**O Level Computer Science (2210) · Chapter 8: Programming**

**Must-know definitions**

- **Library routines** in 2210 pseudocode: MOD(17, 5) = 2, DIV(17, 5) = 3, ROUND(3.567, 2) = 3.57, RANDOM() gives a random number between 0 and 1.
- **String routines**: LENGTH("Flacq") = 5, SUBSTRING("Flacq", 1, 3) = "Fla" (start position, then how many characters; the first character is position 1), UCASE, LCASE.
- **Function**: a sub-program that **returns a value**, so it is used in an expression: Cost ← CalcFare(12, TRUE).
- **Procedure**: a sub-program that does a task but **does not return a value**: CALL ShowMenu().
- **Parameter**: a value passed into a procedure or function.
- **Local variable**: declared inside a sub-program, only exists there. **Global variable**: can be used anywhere in the program.

**Syntax to copy**

~~~
FUNCTION Average(Total : REAL, Count : INTEGER) RETURNS REAL
    RETURN Total / Count
ENDFUNCTION

PROCEDURE Line(Size : INTEGER)
    FOR i ← 1 TO Size
        OUTPUT "*"
    NEXT i
ENDPROCEDURE
~~~

**Common mistakes**

- Forgetting to **initialise** totals to 0 before a loop.
- Using a FOR loop for input validation. Use WHILE or REPEAT, because you do not know how many tries are needed.
- Mixing up the order of indexes in a 2D array. Decide "[row, column]" and stick to it.

**Exam technique (15-mark scenario)**

- Read the task, then tick off every requirement as you code it. Each requirement is worth marks.
- Use the array names given in the question exactly, add comments, use meaningful identifiers, validate every input, and output with a message.
