# Answer scheme
**AS Level Computer Science (9618) · Chapter 11: Programming**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. State [4 marks]
*P2 style, syllabus 11.1*

> The variable Place is assigned the value "Grand Baie".

State the value returned by each expression.
(a) LENGTH(Place)
(b) MID(Place, 7, 4)
(c) MOD(17, 5)
(d) DIV(17, 5)

**Mark points**

- (a) 1 mark: 10
- (b) 1 mark: "Baie"
- (c) 1 mark: 2
- (d) 1 mark: 3

**Model answer**

Number the characters first: G1 r2 a3 n4 d5 (space)6 B7 a8 i9 e10.

- **(a)** 10 (the space counts as a character)
- **(b)** "Baie" (start at position 7, take 4 characters)
- **(c)** 2 (17 = 3 x 5 + **2**, MOD gives the remainder)
- **(d)** 3 (DIV gives the whole number of times 5 goes into 17)

## 2. Explain [4 marks]
*P2 style, syllabus 11.3*

>     PROCEDURE Change(BYVAL A : INTEGER, BYREF B : INTEGER)
>         A ← A + 10
>         B ← B + 10
>     ENDPROCEDURE
> 
>     X ← 1
>     Y ← 2
>     CALL Change(X, Y)
>     OUTPUT X, " ", Y

State the output of this pseudocode and explain why it is produced.

**Mark points**

- 1 mark: output is 1 12
- 1 mark: A is passed by value, so a copy of X is changed and X stays 1
- 1 mark: B is passed by reference, so the address of Y is passed
- 1 mark: the change to B changes Y itself, so Y becomes 12

**Model answer**

**Output: 1 12**

- A is passed **BYVAL**: the procedure gets a **copy** of X. Adding 10 changes only the copy, so **X is still 1**.
- B is passed **BYREF**: the procedure gets the **address** of Y, so B and Y are the same memory location. Adding 10 to B **changes Y to 12**.

## 3. Write [6 marks]
*P2 style, syllabus 11.3*

> A school in Vacoas gives each locker a code. A valid code is exactly 6 characters long: the first 2 characters are upper case letters (A to Z) and the last 4 are digits (0 to 9), for example KB2041.

Write pseudocode for a function IsValidCode() that takes a code as a parameter and returns TRUE if the code is valid and FALSE otherwise.

**Mark points**

- 1 mark: function header with STRING parameter and RETURNS BOOLEAN
- 1 mark: checks LENGTH = 6
- 1 mark: loop through the characters / checks each character using MID(Code, Index, 1)
- 1 mark: first two characters checked to be between "A" and "Z"
- 1 mark: characters 3 to 6 checked to be between "0" and "9"
- 1 mark: correct BOOLEAN returned in every case

**Model answer**

**Understand:** test cases: "KB2041" valid; "KB204" too short; "kB2041" lower case; "KBX041" letter where a digit should be.

**Decompose:** check the length first (if it is wrong, nothing else matters), then check each position with a different rule for positions 1 to 2 and 3 to 6.

    FUNCTION IsValidCode(Code : STRING) RETURNS BOOLEAN
        DECLARE Index : INTEGER
        DECLARE Ch : STRING
        DECLARE Valid : BOOLEAN
        Valid ← TRUE
        IF LENGTH(Code) <> 6 THEN
            Valid ← FALSE
        ELSE
            FOR Index ← 1 TO 6
                Ch ← MID(Code, Index, 1)
                IF Index <= 2 THEN
                    IF Ch < "A" OR Ch > "Z" THEN
                        Valid ← FALSE        // not an upper case letter
                    ENDIF
                ELSE
                    IF Ch < "0" OR Ch > "9" THEN
                        Valid ← FALSE        // not a digit
                    ENDIF
                ENDIF
            NEXT Index
        ENDIF
        RETURN Valid
    ENDFUNCTION

**Check:** "kB2041": "k" > "Z" in character order, so Valid becomes FALSE. "KBX041": position 3 is "X", which is > "9", so FALSE. "KB2041" passes every test and returns TRUE.

## 4. Explain [2 marks]
*P2 style, syllabus 11.2*

A program asks the user for a PIN and keeps asking until a 4-digit PIN is entered. Explain why a REPEAT ... UNTIL loop is more suitable than a FOR loop for this task.

**Mark points**

- 1 mark: the number of attempts is not known in advance, so a count-controlled FOR loop cannot be used
- 1 mark: REPEAT is post-condition, so the input happens at least once before the condition is tested

**Model answer**

- The number of attempts **is not known in advance**, so a count-controlled **FOR** loop does not fit.
- REPEAT ... UNTIL is a **post-condition** loop, so the PIN is **input at least once** before it is checked, which is exactly what is needed.

## 5. Write [9 marks]
*P2 style, syllabus 11.1, 11.2, 11.3*

> A bike rental shop in Flic en Flac records each rental as one line in the text file Rentals.txt. Each line holds a bike ID, a comma, then the number of whole hours rented, for example:
> 
>     BK07,3
>     BK12,10
>     BK03,5
> 
> Bikes cost Rs 150 per hour. The file contains at least one line.

Write pseudocode for a procedure RentalReport() that:

- reads every line of Rentals.txt
- separates the bike ID and the hours
- outputs the bike ID and the income for that rental
- after the whole file has been read, outputs the total income and the bike ID of the rental with the most hours.

**Mark points**

- 1 mark: file opened FOR READ and closed at the end
- 1 mark: loop WHILE NOT EOF reading one line per iteration with READFILE
- 1 mark: finds the position of the comma (loop with MID or equivalent)
- 1 mark: bike ID extracted with LEFT (or MID) up to the comma
- 1 mark: hours extracted with RIGHT (or MID) after the comma and converted with STR_TO_NUM
- 1 mark: income = hours x 150 and output with the bike ID
- 1 mark: total income initialised and accumulated
- 1 mark: maximum hours and its bike ID initialised and updated
- 1 mark: total and most used bike output after the loop

**Model answer**

**Step 1, understand.** Input: lines like "BK12,10". Output per line: ID and income. Output at end: total and busiest rental. Hand test with the sample: incomes 450, 1500, 750; total 2700; most hours BK12.

**Step 2, decompose.**

1. Open the file, loop until EOF, read a line.
2. Find the comma position (it is not always in the same place if hours have 1 or 2 digits).
3. ID = characters before the comma; hours = characters after it, converted to a number.
4. Income, output, add to the total.
5. Compare hours with the maximum so far.
6. After the loop: close the file and output the results.

**Step 3, pseudocode.**

    PROCEDURE RentalReport()
        CONSTANT RatePerHour = 150
        DECLARE Line : STRING
        DECLARE Pos : INTEGER
        DECLARE CommaPos : INTEGER
        DECLARE BikeID : STRING
        DECLARE Hours : INTEGER
        DECLARE Income : INTEGER
        DECLARE TotalIncome : INTEGER
        DECLARE MaxHours : INTEGER
        DECLARE MaxBike : STRING

        TotalIncome ← 0
        MaxHours ← -1
        MaxBike ← ""
        OPENFILE "Rentals.txt" FOR READ
        WHILE NOT EOF("Rentals.txt")
            READFILE "Rentals.txt", Line
            // find the comma
            CommaPos ← 0
            FOR Pos ← 1 TO LENGTH(Line)
                IF MID(Line, Pos, 1) = "," THEN
                    CommaPos ← Pos
                ENDIF
            NEXT Pos
            // split the line
            BikeID ← LEFT(Line, CommaPos - 1)
            Hours ← STR_TO_NUM(RIGHT(Line, LENGTH(Line) - CommaPos))
            // process this rental
            Income ← Hours * RatePerHour
            OUTPUT BikeID, ": Rs ", Income
            TotalIncome ← TotalIncome + Income
            IF Hours > MaxHours THEN
                MaxHours ← Hours
                MaxBike ← BikeID
            ENDIF
        ENDWHILE
        CLOSEFILE "Rentals.txt"
        OUTPUT "Total income: Rs ", TotalIncome
        OUTPUT "Most hours: ", MaxBike
    ENDPROCEDURE

**Step 4, check with a trace of the split.**

| Line | LENGTH | CommaPos | BikeID | RIGHT(...) | Hours | Income |
|---|---|---|---|---|---|---|
| BK07,3 | 6 | 5 | BK07 | "3" | 3 | 450 |
| BK12,10 | 7 | 5 | BK12 | "10" | 10 | 1500 |
| BK03,5 | 6 | 5 | BK03 | "5" | 5 | 750 |

Total 2700, most hours BK12. Matches the hand test. The 2-digit hours line is the important test: RIGHT uses LENGTH(Line) - CommaPos, so it still takes every character after the comma.
