# Answer scheme
**AS Level Computer Science (9618) · Chapter 10: Data types and structures**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. State [4 marks]
*P2 style, syllabus 10.1*

> A phone repair shop in Curepipe stores, for each repair: the customer's phone number (for example 57123456), the repair cost in rupees (for example 1250.50), whether the repair is finished, and the date the phone was booked in.

State the most appropriate data type for each of the four items. Justify your choice for the phone number.

**Mark points**

- 1 mark: phone number: STRING, because it is not used in calculations / may begin with 0 or + / may contain spaces
- 1 mark: repair cost: REAL
- 1 mark: finished: BOOLEAN
- 1 mark: date booked in: DATE

**Model answer**

| Item | Data type |
|---|---|
| Phone number | **STRING**: it is never used in arithmetic, and a number could start with 0 or + which an INTEGER would lose |
| Repair cost | **REAL**: it can have a decimal part (cents) |
| Finished | **BOOLEAN**: only TRUE or FALSE |
| Date booked in | **DATE** |

## 2. Write [3 marks]
*P2 style, syllabus 10.1, 10.2*

> A phone repair shop in Curepipe stores, for each repair: the customer's phone number (for example 57123456), the repair cost in rupees (for example 1250.50), whether the repair is finished, and the date the phone was booked in.

Write pseudocode to declare a record type RepairRecord with the fields Phone, Cost, Repaired and DateIn, and a global array Repairs that can hold 100 of these records.

**Mark points**

- 1 mark: TYPE RepairRecord ... ENDTYPE
- 1 mark: four fields declared with suitable data types
- 1 mark: DECLARE Repairs : ARRAY[1:100] OF RepairRecord

**Model answer**

    TYPE RepairRecord
        DECLARE Phone : STRING
        DECLARE Cost : REAL
        DECLARE Repaired : BOOLEAN
        DECLARE DateIn : DATE
    ENDTYPE

    DECLARE Repairs : ARRAY[1:100] OF RepairRecord

Each field is then reached with a dot, e.g. Repairs[3].Cost.

## 3. Write [6 marks]
*P2 style, syllabus 10.2*

> The global array Repairs[1:100] of RepairRecord holds the shop's 100 repairs. Each record has the fields Phone (STRING), Cost (REAL), Repaired (BOOLEAN) and DateIn (DATE).

Write pseudocode for a function FindRepair() that takes a phone number as a parameter and performs a linear search of Repairs. It returns the index of the first record with that phone number, or -1 if there is none. The search must stop as soon as the phone number is found.

**Mark points**

- 1 mark: function header with STRING parameter and RETURNS INTEGER
- 1 mark: result/flag initialised to -1 and index initialised to 1
- 1 mark: conditional loop that stops at the end of the array (index <= 100)
- 1 mark: loop also stops when found
- 1 mark: compares Repairs[Index].Phone with the parameter and stores the index when equal
- 1 mark: index incremented inside the loop and result returned after the loop, ENDFUNCTION

**Model answer**

**Understand:** input is one phone number; output is an index or -1. "Stop as soon as found" means a **conditional** loop, not a FOR loop.

**Decompose:** start at index 1 with result -1; loop while there are records left AND nothing found; compare; move on; return.

    FUNCTION FindRepair(SearchPhone : STRING) RETURNS INTEGER
        DECLARE Index : INTEGER
        DECLARE Result : INTEGER
        Result ← -1
        Index ← 1
        WHILE Index <= 100 AND Result = -1
            IF Repairs[Index].Phone = SearchPhone THEN
                Result ← Index        // found: this also ends the loop
            ENDIF
            Index ← Index + 1
        ENDWHILE
        RETURN Result
    ENDFUNCTION

**Check:** if the number is in record 3, the loop runs for indexes 1, 2, 3, then Result is 3 and the loop stops. If it is not in the array, Index reaches 101, the loop ends and -1 is returned.

## 4. Write [5 marks]
*P2 style, syllabus 10.3*

> The global array Repairs[1:100] of RepairRecord holds the shop's 100 repairs. Each record has the fields Phone (STRING), Cost (REAL), Repaired (BOOLEAN) and DateIn (DATE).

Write pseudocode for a procedure SaveUnrepaired() that writes the phone number of every repair that is not finished to a new text file ToDo.txt, one per line. After closing the file, it outputs how many phone numbers were written.

**Mark points**

- 1 mark: file opened FOR WRITE (and closed after the loop)
- 1 mark: loop through all 100 records
- 1 mark: checks Repaired = FALSE (or NOT Repaired)
- 1 mark: WRITEFILE of the Phone field
- 1 mark: counter initialised, incremented when a line is written, and output after CLOSEFILE

**Model answer**

**Plan:** a new file, so mode **WRITE**. Every record must be checked, so a **FOR** loop is right. Count as I write.

    PROCEDURE SaveUnrepaired()
        DECLARE Index : INTEGER
        DECLARE Count : INTEGER
        Count ← 0
        OPENFILE "ToDo.txt" FOR WRITE
        FOR Index ← 1 TO 100
            IF Repairs[Index].Repaired = FALSE THEN
                WRITEFILE "ToDo.txt", Repairs[Index].Phone
                Count ← Count + 1
            ENDIF
        NEXT Index
        CLOSEFILE "ToDo.txt"
        OUTPUT Count, " phones still to be repaired"
    ENDPROCEDURE

## 5. Complete [5 marks]
*P2 style, syllabus 10.4*

> A stack is implemented using a 1D array Stack[1:5] and a variable TopPointer. TopPointer is 0 when the stack is empty and points to the top item otherwise. The array starts empty.

(a) The following operations are carried out in order: PUSH 'A', PUSH 'B', POP, PUSH 'C', PUSH 'D', POP. Give the value returned by each POP, the final value of TopPointer, and the contents of Stack[1] to Stack[3] after the operations. [4]
(b) State how the removal of items from a queue differs from a stack. [1]

**Mark points**

- (a) 1 mark: first POP returns 'B'
- (a) 1 mark: second POP returns 'D'
- (a) 1 mark: final TopPointer = 2
- (a) 1 mark: Stack[1] = 'A', Stack[2] = 'C', Stack[3] = 'D' (still in the array but not part of the stack)
- (b) 1 mark: a queue removes the item that was added first (FIFO) from the front; a stack removes the item added last (LIFO) from the top

**Model answer**

**(a)** Track the pointer after each step:

| Operation | TopPointer | Stack[1] | Stack[2] | Stack[3] | Returned |
|---|---|---|---|---|---|
| PUSH 'A' | 1 | A | | | |
| PUSH 'B' | 2 | A | B | | |
| POP | 1 | A | B | | **B** |
| PUSH 'C' | 2 | A | C | | |
| PUSH 'D' | 3 | A | C | D | |
| POP | 2 | A | C | D | **D** |

- The POPs return **'B'** then **'D'**.
- Final **TopPointer = 2**.
- Stack[1] = 'A', Stack[2] = 'C', Stack[3] = **'D'**. 'D' is still in the array because POP only moves the pointer, but it is **no longer part of the stack**.

**(b)** A queue removes the item that has been there **longest**, from the **front** (FIFO), while a stack removes the item added **most recently**, from the **top** (LIFO).
