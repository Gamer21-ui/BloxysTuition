# Answer scheme
**O Level Computer Science (2210) · Chapter 8: Programming**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. State [4 marks]
*P2 style, syllabus 8.1*

> A bus company in Flacq stores data about each journey.

State the most suitable data type for each item:
(a) the number of seats on the bus
(b) the ticket price in rupees, e.g. 38.50
(c) whether the ticket is a return ticket
(d) the first letter of the passenger's surname

**Mark points**

- 1 mark: (a) INTEGER
- 1 mark: (b) REAL
- 1 mark: (c) BOOLEAN
- 1 mark: (d) CHAR

**Model answer**

- **(a) INTEGER**: seats are always a whole number.
- **(b) REAL**: the price has a decimal part (38.50).
- **(c) BOOLEAN**: only two values, TRUE (return) or FALSE.
- **(d) CHAR**: a single character.

## 2. Write [4 marks]
*P2 style, syllabus 8.1*

Write pseudocode that:

- inputs a student's full name
- outputs the number of characters in the name
- outputs the first three characters of the name in upper case.

**Mark points**

- 1 mark: INPUT of the name into a variable, with a prompt
- 1 mark: use of LENGTH(Name)
- 1 mark: use of SUBSTRING(Name, 1, 3)
- 1 mark: use of UCASE on the substring and both results output

**Model answer**

**Understand**: one input (a string), two outputs. Test: "Priya Ramsamy" has 13 characters and the first three in upper case are "PRI".

**Pseudocode**:

~~~
OUTPUT "Enter the student's full name"
INPUT FullName
NameLength ← LENGTH(FullName)
FirstThree ← UCASE(SUBSTRING(FullName, 1, 3))
OUTPUT "Number of characters: ", NameLength
OUTPUT "First three letters: ", FirstThree
~~~

**Check**: "Priya Ramsamy" gives 13 (the space counts as a character) and "PRI".

## 3. Write / Explain [5 marks]
*P2 style, syllabus 8.1*

> A taxi in Port Louis charges Rs 30 plus Rs 4 for each kilometre. Students pay half price.

(a) Write a function CalcFare that takes the distance in kilometres and whether the passenger is a student, and returns the fare. [4]
(b) Explain why the variable used to store the fare inside the function should be a local variable. [1]

**Mark points**

- (a) 1 mark: function header with two parameters and RETURNS REAL, and ENDFUNCTION
- (a) 1 mark: calculates 30 + Distance * 4
- (a) 1 mark: halves the fare if the passenger is a student
- (a) 1 mark: returns the fare
- (b) 1 mark: it only exists inside the function, so it cannot be changed by mistake by other parts of the program / the same name can be used elsewhere / memory is freed when the function ends

**Model answer**

**(a)** Understand: inputs are Distance (REAL) and IsStudent (BOOLEAN), the output is the fare. Test: 12.5 km for a student = (30 + 50) ÷ 2 = Rs 40.

~~~
FUNCTION CalcFare(Distance : REAL, IsStudent : BOOLEAN) RETURNS REAL
    DECLARE Fare : REAL          // local variable
    Fare ← 30 + Distance * 4
    IF IsStudent = TRUE THEN
        Fare ← Fare / 2          // students pay half
    ENDIF
    RETURN Fare
ENDFUNCTION
~~~

It is called like this: Cost ← CalcFare(12.5, TRUE), which stores 40.

**(b)** A **local** variable only exists **inside the function**, so no other part of the program can change it by mistake, and the name Fare can be reused elsewhere.

## 4. Write / Explain [5 marks]
*P2 style, syllabus 8.3*

> A library in Rose-Hill stores the names of 20 members in the array Members[1:20].

(a) Write pseudocode to store all 20 names in a text file called members.txt. [4]
(b) Explain why the names are stored in a file instead of only in the array. [1]

**Mark points**

- (a) 1 mark: OPENFILE "members.txt" FOR WRITE
- (a) 1 mark: loop from 1 to 20
- (a) 1 mark: WRITEFILE "members.txt", Members[Index] inside the loop
- (a) 1 mark: CLOSEFILE "members.txt" after the loop
- (b) 1 mark: data in the array is lost when the program closes; a file stores it permanently so it can be used next time

**Model answer**

**(a)** Decompose: open the file for writing, loop through the array writing one name per line, close the file **after** the loop (not inside it).

~~~
OPENFILE "members.txt" FOR WRITE
FOR Index ← 1 TO 20
    WRITEFILE "members.txt", Members[Index]   // one name per line
NEXT Index
CLOSEFILE "members.txt"
~~~

**(b)** The array is stored in RAM, so the names are **lost when the program ends**. A file keeps the data **permanently**, so it can be read again the next time the program runs.

## 5. Write a program [15 marks]
*P2 style, syllabus 8.2*

> Chez Anaïs, a café in Flacq, sells 5 types of drink. The program uses these arrays:
> 
> - DrinkName[1:5] stores the name of each drink (already filled in)
> - Price[1:5] stores the price of each drink in rupees (already filled in)
> - Sales[1:5, 1:7] stores how many of each drink were sold on each day of the week (row = drink, column = day)

Write a program that:

- allows the manager to enter the number of each drink sold on each of the 7 days, storing the values in Sales
- validates each input: it must be a whole number from 0 to 200
- calculates the total number sold and the income for each drink for the week
- outputs the name, total number sold and income for each drink
- finds and outputs the name of the drink with the highest income
- finds and outputs the day number with the highest total number of drinks sold.
You must use pseudocode or program code and add comments to explain how your code works. All inputs and outputs must contain suitable messages.

**Mark points**

- Marked by levels: decide the level from how much of the task works, then the mark within it.
- Level 4 (13-15): every requirement met, logic correct and efficient, arrays used correctly with both indexes, all inputs validated, clear comments and meaningful identifiers
- Level 3 (9-12): most requirements met with minor errors, e.g. one total or one maximum missing or wrong, some comments
- Level 2 (5-8): input and some calculations work, but outputs, validation or the maximums are missing or faulty
- Level 1 (1-4): a few relevant statements, e.g. a loop or an input, with little working logic
- Indicative content: nested loops for drink and day; prompts naming the drink and day; validation loop for range 0 to 200 and whole number; storing into Sales[Drink, Day]
- Indicative content: totals initialised to 0; weekly total per drink; income = total × Price[Drink]; per-day totals
- Indicative content: output for each drink with messages; highest income found by comparing and storing the index; highest day found the same way; output with messages
- Indicative content: comments explaining each section; meaningful identifiers; correct use of 2210 pseudocode keywords

**Model answer**

**Step 1, understand**

- Inputs: 5 drinks × 7 days = 35 numbers, each 0 to 200 and a whole number.
- Outputs: for each drink its name, weekly total and income; the best-earning drink; the busiest day.
- Hand test: if Alouda sells 10 every day at Rs 60, its total is 70 and its income is Rs 4200.

**Step 2, decompose**

1. Nested loop (drink, then day) to input and validate each value into Sales.
2. Loop to add up each drink's row (weekly total) and each day's column (day total); income = total × price.
3. Loop to output each drink's report.
4. Find the index of the highest income (store the index, not just the value, so the name can be output).
5. Find the index of the highest day total.

**Step 3, pseudocode**

~~~
// Chez Anais weekly drinks report
// DrinkName[1:5] and Price[1:5] are already filled in
DECLARE Sales : ARRAY[1:5, 1:7] OF INTEGER
DECLARE WeekTotal : ARRAY[1:5] OF INTEGER
DECLARE Income : ARRAY[1:5] OF REAL
DECLARE DayTotal : ARRAY[1:7] OF INTEGER
DECLARE Drink, Day, BestDrink, BestDay : INTEGER
DECLARE Number : REAL       // REAL so a decimal entry can be caught

// 1. Input and validate the sales for every drink on every day
FOR Drink ← 1 TO 5
    FOR Day ← 1 TO 7
        OUTPUT "How many ", DrinkName[Drink], " were sold on day ", Day, "?"
        INPUT Number
        // must be a whole number from 0 to 200
        WHILE Number < 0 OR Number > 200 OR Number <> ROUND(Number, 0) DO
            OUTPUT "Invalid. Enter a whole number from 0 to 200"
            INPUT Number
        ENDWHILE
        Sales[Drink, Day] ← Number
    NEXT Day
NEXT Drink

// 2. Calculate the totals for each drink and each day
FOR Day ← 1 TO 7
    DayTotal[Day] ← 0
NEXT Day
FOR Drink ← 1 TO 5
    WeekTotal[Drink] ← 0
    FOR Day ← 1 TO 7
        WeekTotal[Drink] ← WeekTotal[Drink] + Sales[Drink, Day]
        DayTotal[Day] ← DayTotal[Day] + Sales[Drink, Day]
    NEXT Day
    Income[Drink] ← WeekTotal[Drink] * Price[Drink]
NEXT Drink

// 3. Output the report for each drink
FOR Drink ← 1 TO 5
    OUTPUT DrinkName[Drink], ": ", WeekTotal[Drink], " sold, income Rs ", ROUND(Income[Drink], 2)
NEXT Drink

// 4. Find the drink with the highest income (store its index)
BestDrink ← 1
FOR Drink ← 2 TO 5
    IF Income[Drink] > Income[BestDrink] THEN
        BestDrink ← Drink
    ENDIF
NEXT Drink
OUTPUT "Drink with the highest income: ", DrinkName[BestDrink]

// 5. Find the day with the most drinks sold
BestDay ← 1
FOR Day ← 2 TO 7
    IF DayTotal[Day] > DayTotal[BestDay] THEN
        BestDay ← Day
    ENDIF
NEXT Day
OUTPUT "Busiest day: day ", BestDay, " with ", DayTotal[BestDay], " drinks sold"
~~~

**Step 4, check with test data**

- Boundary: 200 is accepted, 201 is rejected and asked again; 0 accepted, -1 rejected.
- Invalid: 12.5 is rejected because ROUND(12.5, 0) is not equal to 12.5.
- Hand test from step 1: Alouda's row of seven 10s gives WeekTotal 70 and Income 4200, matching the plan.
- If two drinks tie on income, the first one found is output, because the comparison uses > not >=.
