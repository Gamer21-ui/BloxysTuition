# Answer scheme
**AS Level Computer Science (9618) · Chapter 9: Algorithm design and problem-solving**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Explain [2 marks]
*P2 style, syllabus 9.1*

> A programmer is writing a bus timetable app for travellers in Mauritius.

Explain what is meant by abstraction, using an example from the bus timetable app.

**Mark points**

- 1 mark: abstraction is removing unnecessary details / keeping only the details needed to solve the problem
- 1 mark: suitable example, e.g. keep stop names, routes and departure times but ignore the bus colour, driver's name or exact road layout

**Model answer**

- **Abstraction** means **removing unnecessary details** so only the information needed to solve the problem is kept.
- Example: the app keeps the **stop names, route numbers and departure times**, but leaves out details such as the **colour of the bus** or the **driver's name**.

## 2. Describe [4 marks]
*P2 style, syllabus 9.1*

> A website needs a module to 'Check that a new password is strong'. A strong password has at least 8 characters, at least one digit and at least one upper case letter.

Explain what is meant by stepwise refinement, and use it to refine the step 'Check that a new password is strong' into more detailed steps.

**Mark points**

- 1 mark: stepwise refinement is breaking a step down into smaller, more detailed steps repeatedly until each can be coded
- Up to 3 marks for refined steps:
- Input the password / find its length and check it is 8 or more
- Loop through each character of the password
- Count (or flag) digits and upper case letters
- After the loop: strong only if length >= 8 AND at least one digit AND at least one upper case letter, otherwise not strong

**Model answer**

**Stepwise refinement** is breaking a step down into **smaller, more detailed steps**, then breaking those down again, until each step is simple enough to **write as code**.

Refining the step:

1. Input the password.
2. Check the length:
   2.1 Find LENGTH(Password).
   2.2 Record whether it is 8 or more.

3. Check each character:
   3.1 Set DigitCount and UpperCount to 0.
   3.2 For each character from position 1 to the length:
       3.2.1 If it is between "0" and "9", add 1 to DigitCount.
       3.2.2 If it is between "A" and "Z", add 1 to UpperCount.

4. Decide: if the length is 8 or more AND DigitCount > 0 AND UpperCount > 0, the password is strong; otherwise it is not.

## 3. Identify [3 marks]
*P2 style, syllabus 9.2*

> This pseudocode should input 20 test marks and output, once, how many marks are greater than 50.
> 
>     01  Count ← 1
>     02  FOR Index ← 1 TO 20
>     03      INPUT Mark
>     04      IF Mark < 50 THEN
>     05          Count ← Count + 1
>     06      ENDIF
>     07      OUTPUT Count
>     08  NEXT Index

Identify the three errors in the pseudocode. For each error, give the line number and the correction.

**Mark points**

- 1 mark: line 01: Count should be initialised to 0 (Count ← 0)
- 1 mark: line 04: condition should be Mark > 50
- 1 mark: line 07: OUTPUT Count should be moved after NEXT Index (outside the loop)

**Model answer**

How I checked: I traced it with two marks in my head (60 and 40). Count started at 1, 40 was counted instead of 60, and a number was printed every time round.

| Line | Error | Correction |
|---|---|---|
| 01 | Count starts at 1, so the result is 1 too high | Count ← 0 |
| 04 | Counts marks **below** 50 | IF Mark > 50 THEN |
| 07 | Output is inside the loop, so it prints 20 times | Move OUTPUT Count to after NEXT Index |

## 4. Write an algorithm [8 marks]
*P2 style, syllabus 9.2*

> Surya drives a minibus between Centre de Flacq and Port Louis. He wants a program to record the number of passengers he carried on each of the 7 days of a week. Each daily number must be a whole number from 0 to 30.

Write pseudocode for an algorithm that:

- inputs the number of passengers for each of the 7 days
- validates each input and asks again until it is valid
- calculates and outputs the total and the average number of passengers per day
- outputs the day number (1 to 7) that had the most passengers. If two days are equal, output the first one.

**Mark points**

- 1 mark: loop that runs exactly 7 times
- 1 mark: input inside the loop with a prompt
- 1 mark: validation loop that repeats while the value is < 0 or > 30
- 1 mark: running total initialised to 0 and updated with each valid value
- 1 mark: highest initialised suitably (e.g. -1 or first value) and compared with each value
- 1 mark: day number of the highest stored when a new highest is found, using > so the first equal day is kept
- 1 mark: average calculated as Total / 7 after the loop
- 1 mark: total, average and busiest day output after the loop

**Model answer**

**Step 1, understand.** Inputs: 7 numbers. Rule: each from 0 to 30. Outputs: total, average, busiest day. Test by hand: 12, 30, 0, 18, 30, 5, 10 gives total 105, average 15, busiest day 2 (the first 30).

**Step 2, decompose.**

1. Loop 7 times (FOR, because the count is known).
2. Input and validate (REPEAT, because it must run at least once).
3. Add to the total.
4. Compare with the highest so far; if bigger, remember the value and the day. Use > not >=, so a later equal day does not replace the first.
5. After the loop: work out the average and output everything.

**Step 3, pseudocode.**

    DECLARE Day : INTEGER
    DECLARE Passengers : INTEGER
    DECLARE Total : INTEGER
    DECLARE Highest : INTEGER
    DECLARE BusiestDay : INTEGER
    DECLARE Average : REAL

    Total ← 0
    Highest ← -1          // lower than any valid value
    BusiestDay ← 0

    FOR Day ← 1 TO 7
        REPEAT
            OUTPUT "Enter passengers for day ", Day
            INPUT Passengers
            IF Passengers < 0 OR Passengers > 30 THEN
                OUTPUT "Invalid: enter a number from 0 to 30"
            ENDIF
        UNTIL Passengers >= 0 AND Passengers <= 30
        Total ← Total + Passengers
        IF Passengers > Highest THEN
            Highest ← Passengers
            BusiestDay ← Day
        ENDIF
    NEXT Day

    Average ← Total / 7
    OUTPUT "Total passengers: ", Total
    OUTPUT "Average per day: ", Average
    OUTPUT "Busiest day: ", BusiestDay

**Step 4, check.** On day 2, an input of 31 is rejected and 30 is accepted (boundary). On day 5 the value 30 is not greater than 30, so BusiestDay stays 2. Total 105, average 15.0. Matches the hand test.

## 5. Describe [3 marks]
*P2 style, syllabus 9.2*

An algorithm can be written as structured English, a flowchart or pseudocode. Describe one advantage of each method.

**Mark points**

- 1 mark: structured English: uses plain English keywords so it is easy for non-programmers/clients to understand
- 1 mark: flowchart: visual/graphical, so the flow of control (decisions and loops) is easy to follow
- 1 mark: pseudocode: close to program code, so it is easy to convert into a high-level language / not tied to one language

**Model answer**

- **Structured English**: uses a limited set of **plain English** words, so a **client who is not a programmer** can check the steps.
- **Flowchart**: **graphical**, so the **flow of control**, such as decisions and loops, is easy to see at a glance.
- **Pseudocode**: **close to real program code**, so it is quick to **translate** into any high-level language, without worrying about one language's exact syntax.
