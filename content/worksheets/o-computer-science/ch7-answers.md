# Answer scheme
**O Level Computer Science (2210) · Chapter 7: Algorithm design and problem-solving**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Give [4 marks]
*P2 style, syllabus 7*

> A program asks a teacher to enter the number of students in a class. The number must be a whole number from 1 to 40 inclusive.

Give one example of each type of test data for this input, and the reason for choosing it:
(a) normal (b) abnormal (c) extreme (d) boundary

**Mark points**

- 1 mark: normal, any whole number from 2 to 39, e.g. 25, which should be accepted
- 1 mark: abnormal, e.g. 55, -4, 'twenty', which should be rejected
- 1 mark: extreme, 1 or 40, the smallest/largest value that is accepted
- 1 mark: boundary, a pair such as 40 and 41 (or 1 and 0): 40 accepted and 41 rejected
- Example and reason both needed for each mark

**Model answer**

- **(a) Normal**: 25. A typical value inside the range, so it should be **accepted**.
- **(b) Abnormal**: 55. Outside the range, so it should be **rejected**.
- **(c) Extreme**: 40. The **largest value that should be accepted**.
- **(d) Boundary**: 40 and 41. 40 is the last value accepted and 41 is the first value rejected, so this tests the **edge of the range** from both sides.

## 2. Complete [4 marks]
*P2 style, syllabus 7*

> This algorithm processes numbers until -1 is entered.
> 
> ~~~
> Count ← 0
> Total ← 0
> Max ← 0
> INPUT Num
> WHILE Num <> -1 DO
>     IF Num > Max THEN
>         Max ← Num
>     ENDIF
>     IF MOD(Num, 2) = 0 THEN
>         Count ← Count + 1
>     ENDIF
>     Total ← Total + Num
>     INPUT Num
> ENDWHILE
> OUTPUT Total, Count, Max
> ~~~

Complete a trace table for the algorithm using the input data: 7, 12, 4, 15, -1

**Mark points**

- 1 mark: Max column correct: 0, 7, 12, 15
- 1 mark: Count column correct: 0, 1, 2
- 1 mark: Total column correct: 0, 7, 19, 23, 38
- 1 mark: Num column correct and output 38, 2, 15

**Model answer**

First I check what each part does: Max keeps the biggest number, Count counts **even** numbers (remainder 0 when divided by 2), Total adds everything. -1 stops the loop and is **not** added.

| Num | Max | Count | Total | OUTPUT |
|---|---|---|---|---|
| | 0 | 0 | 0 | |
| 7 | 7 | | 7 | |
| 12 | 12 | 1 | 19 | |
| 4 | | 2 | 23 | |
| 15 | 15 | | 38 | |
| -1 | | | | 38, 2, 15 |

Check: 7 + 12 + 4 + 15 = 38, the even numbers are 12 and 4 (Count 2), and the largest is 15.

## 3. Identify and correct [6 marks]
*P2 style, syllabus 7*

> This algorithm should search the array Names[1:50] for a name entered by the user, and output its position. It contains three errors.
> 
> ~~~
> 01  Found ← TRUE
> 02  Index ← 1
> 03  INPUT SearchName
> 04  WHILE Found = FALSE AND Index < 50 DO
> 05      IF Names[Index] = SearchName THEN
> 06          Found ← TRUE
> 07      ENDIF
> 08      Index ← Index + 1
> 09  ENDWHILE
> 10  IF Found = TRUE THEN
> 11      OUTPUT SearchName, " found at position ", Index
> 12  ELSE
> 13      OUTPUT "Not found"
> 14  ENDIF
> ~~~

Identify the line number of each error and write the corrected line.

**Mark points**

- 1 mark: line 01 identified
- 1 mark: correction: Found ← FALSE
- 1 mark: line 04 identified
- 1 mark: correction: WHILE Found = FALSE AND Index <= 50 DO (accept Index < 51)
- 1 mark: line 11 identified
- 1 mark: correction: OUTPUT SearchName, " found at position ", Index - 1
- Correction mark only if it fixes the error without creating a new one

**Model answer**

I dry-run it in my head first. If Found starts TRUE, the loop never runs, so nothing is ever searched. That is error 1.

- **Line 01**: Found must start as FALSE, otherwise the loop condition is false straight away.
  Corrected: **Found ← FALSE**

- **Line 04**: Index < 50 stops before checking Names[50], so the last name is never searched.
  Corrected: **WHILE Found = FALSE AND Index <= 50 DO**

- **Line 11**: Index is increased on line 08 after the name is found, so it is one too big.
  Corrected: **OUTPUT SearchName, " found at position ", Index - 1**

## 4. Write an algorithm [6 marks]
*P2 style, syllabus 7*

> The prices of 8 items in a Mahébourg shop are stored in the array Prices[1:8] (REAL).

Write an algorithm in pseudocode that uses a bubble sort to put the prices into ascending order. The algorithm should stop as soon as no swaps are made in a pass.

**Mark points**

- 1 mark: outer loop that repeats the passes
- 1 mark: inner loop through the array with correct limits (1 to 7, or reducing each pass)
- 1 mark: compares adjacent elements, Prices[Index] > Prices[Index + 1]
- 1 mark: swaps using a temporary variable
- 1 mark: flag set to FALSE at the start of each pass and TRUE when a swap is made
- 1 mark: outer loop stops when no swaps are made in a pass

**Model answer**

**Understand**: ascending means smallest first. Bubble sort compares **neighbours** and swaps them if they are in the wrong order. After each pass the largest remaining value has 'bubbled' to the end.

**Decompose**: (1) repeat passes, (2) in each pass loop through the neighbours, (3) compare and swap with a Temp variable, (4) remember if any swap happened, (5) stop when a pass has no swaps.

**Pseudocode**:

~~~
Last ← 8
REPEAT
    Swapped ← FALSE
    FOR Index ← 1 TO Last - 1
        IF Prices[Index] > Prices[Index + 1] THEN
            // swap the neighbours using Temp so no value is lost
            Temp ← Prices[Index]
            Prices[Index] ← Prices[Index + 1]
            Prices[Index + 1] ← Temp
            Swapped ← TRUE
        ENDIF
    NEXT Index
    Last ← Last - 1   // the last item is now in place
UNTIL Swapped = FALSE OR Last = 1
~~~

**Check**: with 30, 10, 20 the first pass swaps 30 and 10, then 30 and 20, giving 10, 20, 30. The next pass makes no swaps, so Swapped stays FALSE and the loop stops.

## 5. Explain [4 marks]
*P2 style, syllabus 7*

> A clinic in Mahébourg enters patients' dates of birth and phone numbers into a computer system.

Explain the difference between validation and verification. Give one example of each that the clinic could use.

**Mark points**

- 1 mark: validation is an automatic check by the computer that data is reasonable / sensible / meets set rules
- 1 mark: validation example, e.g. a range check that the date of birth is not in the future / a length or format check on the phone number
- 1 mark: verification checks that data has been entered or copied accurately / matches the original
- 1 mark: verification example, e.g. double entry of the phone number, or a visual check against the patient's form

**Model answer**

- **Validation** is an **automatic check** by the computer that the data is **reasonable** and follows set rules. Example: a **format check** that the phone number has the right number of digits, or a **range check** that the date of birth is not in the future.
- **Verification** checks that the data has been **entered accurately**, matching the original. Example: **double entry**, where the receptionist types the phone number twice and the computer checks both match, or a **visual check** against the patient's form.
