# Answer scheme
**AS Level Computer Science (9618) · Chapter 12: Software development**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Justify [4 marks]
*P2 style, syllabus 12.1*

> IslandHop, a start-up in Grand Baie, is building a booking app for boat tours. The owners are not sure exactly what features tourists want and expect to change their minds after seeing early versions.

Recommend whether IslandHop should use the waterfall model or an iterative model for developing the app. Justify your recommendation.

**Mark points**

- 1 mark: recommends an iterative model (or RAD)
- Up to 3 marks for justification:
- Requirements are not clear/likely to change, and iterative cycles allow changes to be added in later versions
- A working version is produced early and tourists/owners can give feedback that shapes the next iteration
- Problems are found early in each cycle, reducing the risk of a finished product that nobody wants
- Waterfall needs all requirements fixed at the start and going back to an earlier stage is difficult/expensive

**Model answer**

**Recommendation: an iterative model.**

- IslandHop's **requirements are not fixed** and will change. An iterative model develops the app in **repeated cycles**, so new or changed features can be added in the next cycle.
- A **working version** is ready early, so the owners and tourists can **give feedback** that shapes the next version.
- Waterfall needs **all requirements agreed at the start** and each stage is finished before the next, so going back to change the design would be **slow and expensive**.

## 2. Write [4 marks]
*P2 style, syllabus 12.2*

> In a structure chart, module Main calls module CalcFee. Main passes Hours (an integer) to CalcFee, and CalcFee returns Fee (a real number) to Main. Main also contains a repeated call to module PrintTicket, which is only called if a flag Paid is TRUE.

(a) State what is represented by a diamond symbol and by a curved arrow in a structure chart. [2]
(b) Write the pseudocode header for CalcFee, written as a function. [2]

**Mark points**

- (a) 1 mark: diamond = selection (a module is called only if a condition is true)
- (a) 1 mark: curved/semi-circular arrow = iteration (modules called repeatedly)
- (b) 1 mark: FUNCTION CalcFee(Hours : INTEGER)
- (b) 1 mark: RETURNS REAL

**Model answer**

**(a)**

- **Diamond**: **selection**, the module below it is only called if a condition is met (e.g. Paid is TRUE).
- **Curved arrow**: **iteration**, the modules under it are called **repeatedly**.

**(b)** One value goes in (Hours) and one comes back (Fee), so it is a function:

    FUNCTION CalcFee(Hours : INTEGER) RETURNS REAL

## 3. Complete [4 marks]
*P2 style, syllabus 12.2*

> An electronic gate at a residence in Moka has four states: Locked, Unlocked, Open and Alarm. The gate starts in Locked.
> 
> - In Locked, a correct PIN changes the state to Unlocked. A wrong PIN entered for the third time changes it to Alarm.
> - In Unlocked, pushing the gate changes it to Open. If 10 seconds pass without a push, it returns to Locked.
> - In Open, closing the gate changes it to Locked.
> - In Alarm, the guard's key resets the gate to Locked.

Complete a state-transition table with the columns Current state, Event and Next state, showing every transition described.

**Mark points**

- 6 rows required; 1 mark for each correct pair of rows, max 4 (or 4 marks for all 6, 3 for 4 or 5, 2 for 3, 1 for 1 or 2):
- Locked, correct PIN, Unlocked
- Locked, third wrong PIN, Alarm
- Unlocked, gate pushed, Open
- Unlocked, 10 seconds without a push, Locked
- Open, gate closed, Locked
- Alarm, guard's key used, Locked

**Model answer**

Method: go through the description sentence by sentence; every "changes to" is one row.

| Current state | Event | Next state |
|---|---|---|
| Locked | Correct PIN entered | Unlocked |
| Locked | Third wrong PIN entered | Alarm |
| Unlocked | Gate pushed | Open |
| Unlocked | 10 seconds with no push | Locked |
| Open | Gate closed | Locked |
| Alarm | Guard's key used | Locked |

## 4. Give [4 marks]
*P2 style, syllabus 12.3*

> A function accepts a driver's age as a whole number. Ages from 16 to 65 inclusive are accepted; all others are rejected.

Give one example of test data for each type: normal, abnormal (erroneous), extreme and boundary. State the expected result of each test.

**Mark points**

- 1 mark: normal, e.g. 40, accepted
- 1 mark: abnormal/erroneous, e.g. 80 or -3 or 'abc', rejected
- 1 mark: extreme, 16 or 65, accepted
- 1 mark: boundary, e.g. 15 rejected and 16 accepted / 65 accepted and 66 rejected

**Model answer**

| Type | Test data | Expected result |
|---|---|---|
| Normal | 40 | Accepted |
| Abnormal (erroneous) | "abc" (or 80) | Rejected |
| Extreme | 65 (largest valid value) | Accepted |
| Boundary | 66 (just outside the limit) and 65 | 66 rejected, 65 accepted |

Extreme data is the largest or smallest **valid** value. Boundary data tests **both sides** of a limit.

## 5. Identify [6 marks]
*P2 style, syllabus 12.3*

> IslandHop, a start-up in Grand Baie, is building a booking app for boat tours.

(a) Identify the type of error in each case. [3]
(i) A loop is written WHILE Seats > 0 but closed with ENDIF.
(ii) The average rating is calculated as Total / 6 when there are 7 ratings.
(iii) The program crashes when it divides the price by a number of passengers that is 0.
(b) Explain the difference between alpha testing and beta testing of the app. [3]

**Mark points**

- (a)(i) 1 mark: syntax error
- (a)(ii) 1 mark: logic error
- (a)(iii) 1 mark: run-time error
- (b) 1 mark: alpha testing is carried out in-house by the developers / company staff
- (b) 1 mark: beta testing is carried out by a selected group of real users outside the company
- (b) 1 mark: alpha happens before beta / beta happens on a nearly finished version, so users find problems under real conditions and give feedback before release

**Model answer**

**(a)**

- (i) **Syntax error**: the code breaks the grammar rules of the language (WHILE must close with ENDWHILE).
- (ii) **Logic error**: the program runs but gives the **wrong result**.
- (iii) **Run-time error**: the program **crashes while running** (division by zero).

**(b)**

- **Alpha testing** is done **in-house** by IslandHop's own developers or staff, on an early version.
- **Beta testing** comes **after alpha**: a nearly finished version is given to a **selected group of real users** outside the company, such as some tourists and tour operators.
- Beta testers use the app in **real conditions** and report problems the developers did not think of, before the app is released.
