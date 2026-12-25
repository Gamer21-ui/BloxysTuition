# Answer scheme
**A Level Computer Science (9618) · Chapter 13: Data representation**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Write pseudocode [4 marks]
*P3 style, syllabus 13.1*

> Ile Verte Buses runs routes across Mauritius. Each journey is either Express, Normal or School. For every journey the company stores the route number (for example 171), the journey type, the departure time and whether the bus has air conditioning.

(a) Write pseudocode to declare an enumerated data type, TJourneyType, for the three journey types. [1]
(b) Write pseudocode to declare a record type, TJourney, to hold the data for one journey. Use TJourneyType in your answer. [3]

**Mark points**

- (a) 1 mark: TYPE TJourneyType = (Express, Normal, School) with brackets and commas
- (b) 1 mark: TYPE TJourney ... ENDTYPE structure
- 1 mark: RouteNumber : INTEGER and DepartureTime : TIME (accept STRING) with DECLARE
- 1 mark: JourneyType : TJourneyType and AirCon : BOOLEAN
- Max 3 for (b). Identifiers must be meaningful

**Model answer**

Thinking path: an enumerated type just lists every value it can take, so the three journey types go in brackets. A record groups different fields about ONE journey, so each piece of data in the stem becomes a field with the best data type: route number is a whole number, time is TIME, air conditioning is yes/no so BOOLEAN.

~~~
// (a)
TYPE TJourneyType = (Express, Normal, School)

// (b)
TYPE TJourney
    DECLARE RouteNumber   : INTEGER
    DECLARE JourneyType   : TJourneyType
    DECLARE DepartureTime : TIME
    DECLARE AirCon        : BOOLEAN
ENDTYPE
~~~

Check: one field per item in the stem (4 items, 4 fields), and the new enumerated type is reused inside the record.

## 2. Explain [4 marks]
*P3 style, syllabus 13.1*

> A program contains these declarations:
> 
>     TYPE TIntPointer = ^INTEGER
>     DECLARE Score : INTEGER
>     DECLARE ScorePtr : TIntPointer

(a) State what is stored in ScorePtr after the statement ScorePtr ← @Score is executed. [1]
(b) Write a pseudocode statement that uses ScorePtr to set Score to 75. [1]
(c) Explain why a pointer is described as a non-composite data type, and give one reason why programmers use pointers. [2]

**Mark points**

- (a) 1 mark: the memory address of (the variable) Score
- (b) 1 mark: ScorePtr^ ← 75
- (c) 1 mark: it is defined without reference to other data types / holds a single value (an address), not a group of values
- 1 mark: to build dynamic data structures such as linked lists or trees / to pass a location so the original data can be changed / to access memory directly

**Model answer**

(a) ScorePtr holds the **memory address** of the variable Score (not the value in Score).

(b)

~~~
ScorePtr^ ← 75
~~~
The ^ after the pointer means "go to the address it holds", so 75 is written into Score.

(c) A pointer is **non-composite** because it is defined without using other data types and holds a single value, an address. Pointers are used to build **dynamic data structures** such as linked lists, where each node points to the next one in memory.

## 3. Describe [5 marks]
*P3 style, syllabus 13.2*

> Lagon Bleu Hotel stores 800 guest records in a random file. Each record has a 5-digit booking number as its key. The address of a record is calculated with the hashing algorithm:
> 
>     Address ← BookingNumber MOD 1000

(a) Calculate the address for booking number 37412. [1]
(b) Booking number 52412 is added next. Explain the problem this causes. [2]
(c) Describe how a record can be found again once it has been stored using an overflow method of your choice. [2]

**Mark points**

- (a) 1 mark: 412
- (b) 1 mark: 52412 MOD 1000 also gives 412 / same address as 37412
- 1 mark: this is a collision, the address is already occupied so the record cannot be stored there
- (c) Any two, max 2:
- Open hashing / linear probing: store it in the next free address (413, 414 ...)
- When searching, hash the key, go to that address, compare the key
- If the key does not match, search the following addresses in order until the record or an empty slot is found
- OR overflow area: store in a separate overflow area, searched serially if the key at the home address does not match

**Model answer**

(a) 37412 MOD 1000 = **412**.

(b) 52412 MOD 1000 is also **412**, so it hashes to the same address as 37412. This is a **collision**: address 412 is already occupied, so the new record cannot be written there.

(c) Using **linear probing** (open hashing): the record is stored in the next free address after 412, for example 413. To find it again, hash the key to get 412, read that record and **compare the key**. If it is not 52412, move to the next address and compare again, repeating until the matching key is found (or an empty slot shows it is not in the file).

## 4. Justify [4 marks]
*P3 style, syllabus 13.2*

> Rivière Payroll Ltd processes the monthly pay of 2000 workers in one run at the end of each month. Its sister company, Rivière Rentals, lets customers check one car's availability at any time from a website.

Justify the most suitable file organisation and access method for each company.

**Mark points**

- Payroll, 1 mark: sequential file (records in key order, e.g. employee number) with sequential access
- 1 mark: every record is processed in one batch run, so reading in order is efficient / no need to jump to single records
- Rentals, 1 mark: random (direct access) file using hashing (accept indexed sequential with direct access)
- 1 mark: one record must be found quickly without reading all the others / fast response needed for an online query

**Model answer**

**Rivière Payroll**: a **sequential file** in employee-number order, read with **sequential access**. All 2000 records are processed in one monthly batch run, so reading every record in order is efficient and there is no need to jump straight to one record.

**Rivière Rentals**: a **random file** with **direct access** using a hashing algorithm on the car registration key. A customer asks about one car at a time, so the program must go straight to that record and answer quickly, instead of reading through every record before it.

## 5. Calculate [8 marks]
*P3 style, syllabus 13.3*

> A computer stores real numbers in floating-point form using 12 bits: an 8-bit mantissa followed by a 4-bit exponent. Both are in two's complement.

(a) Convert this normalised number to denary. Show your working.
    Mantissa 01101000   Exponent 0011 [2]
(b) Convert this number to denary.
    Mantissa 10110000   Exponent 0010 [2]
(c) Write -3.75 as a normalised floating-point number in this format. Show your working. [3]
(d) Explain why 0.1 cannot be stored exactly in this format. [1]

**Mark points**

- (a) 1 mark: exponent = 3, so 0.1101 becomes 0110.1
- 1 mark: 6.5
- (b) 1 mark: exponent = 2 / mantissa = -1 + 1/4 + 1/8 = -0.625
- 1 mark: -2.5
- (c) 1 mark: 3.75 = 11.11 = 0.1111 x 2^2
- 1 mark: two's complement of mantissa 01111000 gives 10001000
- 1 mark: exponent 0010 (whole answer 10001000 0010)
- (d) 1 mark: 0.1 in binary is a recurring fraction / cannot be made from a finite sum of powers of 1/2 with 7 bits, so it is rounded (rounding error)

**Model answer**

**(a)** Exponent 0011 = +3. Mantissa 0.1101000. Move the binary point 3 places right: 0110.1000.
0110.1 = 4 + 2 + 0.5 = **6.5**

**(b)** Exponent 0010 = +2. Mantissa 1.0110000 with place values -1 . 1/2 1/4 1/8:
-1 + 1/4 + 1/8 = -0.625, then x 2^2 = **-2.5**
(Check by moving the point 2 right: 101.10000 = -4 + 1 + 0.5 = -2.5.)

**(c)** Step 1, the positive number: 3.75 = 11.11 in binary = 0.1111 x 2^2, so mantissa 01111000, exponent 2.
Step 2, make the mantissa negative with two's complement: invert 01111000 to get 10000111, add 1 to get **10001000**.
Step 3, check it is normalised: it starts 1.0, good. Check value: -1 + 1/16 = -0.9375, x 4 = -3.75.
Answer: mantissa **10001000**, exponent **0010**.

**(d)** 0.1 in binary is a **recurring fraction** (0.000110011...), so it cannot be made exactly from the limited mantissa bits. It must be rounded, giving a **rounding error**.
