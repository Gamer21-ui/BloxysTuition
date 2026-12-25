# o-computer-science chapter 7: practice questions
Total: 24 marks. Answer every part. Marks for each part are in [brackets].

> A program asks a teacher to enter the number of students in a class. The number must be a whole number from 1 to 40 inclusive.

**1.** Give one example of each type of test data for this input, and the reason for choosing it:
(a) normal (b) abnormal (c) extreme (d) boundary **[4]**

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

**2.** Complete a trace table for the algorithm using the input data: 7, 12, 4, 15, -1 **[4]**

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

**3.** Identify the line number of each error and write the corrected line. **[6]**

> The prices of 8 items in a Mahébourg shop are stored in the array Prices[1:8] (REAL).

**4.** Write an algorithm in pseudocode that uses a bubble sort to put the prices into ascending order. The algorithm should stop as soon as no swaps are made in a pass. **[6]**

> A clinic in Mahébourg enters patients' dates of birth and phone numbers into a computer system.

**5.** Explain the difference between validation and verification. Give one example of each that the clinic could use. **[4]**

---
Real past papers and mark schemes: https://www.cambridgeinternational.org/programmes-and-qualifications/cambridge-o-level-computer-science-2210/past-papers/