# Answer scheme
**O Level Computer Science (2210) · Chapter 9: Databases**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. State / Identify [4 marks]
*P2 style, syllabus 9*

> A pharmacy in Curepipe stores data about its medicines in a database table called MEDICINE.
> 
> | MedID | MedName | Category | Price | StockLevel | NeedsPrescription |
> |---|---|---|---|---|---|
> | M001 | Paracetamol 500mg | Pain | 45.00 | 120 | FALSE |
> | M002 | Amoxicillin 250mg | Antibiotic | 180.50 | 35 | TRUE |
> | M003 | Cetirizine 10mg | Allergy | 95.00 | 60 | FALSE |
> | M004 | Ibuprofen 400mg | Pain | 75.00 | 15 | FALSE |
> | M005 | Salbutamol inhaler | Asthma | 260.00 | 8 | TRUE |
> | M006 | Loratadine 10mg | Allergy | 110.00 | 0 | FALSE |
> | M007 | Omeprazole 20mg | Stomach | 150.00 | 42 | TRUE |

(a) State the number of fields and the number of records in the table MEDICINE. [2]
(b) Identify the most suitable primary key and give a reason for your choice. [2]

**Mark points**

- (a) 1 mark: 6 fields
- (a) 1 mark: 7 records
- (b) 1 mark: MedID
- (b) 1 mark: it holds a unique value for every record / no two medicines have the same MedID

**Model answer**

**(a)** Count the columns: MedID, MedName, Category, Price, StockLevel, NeedsPrescription = **6 fields**. Count the rows below the header: M001 to M007 = **7 records**.

**(b)** **MedID**, because it holds a **unique value for every record**, so each medicine can be identified. Category repeats (Pain, Allergy), so it could not be the key.

## 2. Write [4 marks]
*P2 style, syllabus 9*

> A pharmacy in Curepipe stores data about its medicines in a database table called MEDICINE.
> 
> | MedID | MedName | Category | Price | StockLevel | NeedsPrescription |
> |---|---|---|---|---|---|
> | M001 | Paracetamol 500mg | Pain | 45.00 | 120 | FALSE |
> | M002 | Amoxicillin 250mg | Antibiotic | 180.50 | 35 | TRUE |
> | M003 | Cetirizine 10mg | Allergy | 95.00 | 60 | FALSE |
> | M004 | Ibuprofen 400mg | Pain | 75.00 | 15 | FALSE |
> | M005 | Salbutamol inhaler | Asthma | 260.00 | 8 | TRUE |
> | M006 | Loratadine 10mg | Allergy | 110.00 | 0 | FALSE |
> | M007 | Omeprazole 20mg | Stomach | 150.00 | 42 | TRUE |

Write an SQL query to show the name and price of all medicines in the Pain category that have a stock level below 50. The results should be shown with the most expensive first.

**Mark points**

- 1 mark: SELECT MedName, Price
- 1 mark: FROM MEDICINE
- 1 mark: WHERE Category = 'Pain' AND StockLevel < 50
- 1 mark: ORDER BY Price DESC

**Model answer**

**Plan**: which fields to show (name, price), which table, which two conditions (both must be true, so AND), which order (most expensive first = descending).

~~~
SELECT MedName, Price
FROM MEDICINE
WHERE Category = 'Pain' AND StockLevel < 50
ORDER BY Price DESC;
~~~

**Check**: Paracetamol is Pain but has 120 in stock, so only Ibuprofen 400mg (Rs 75.00) is shown.

## 3. Give [3 marks]
*P2 style, syllabus 9*

> A pharmacy in Curepipe stores data about its medicines in a database table called MEDICINE.
> 
> | MedID | MedName | Category | Price | StockLevel | NeedsPrescription |
> |---|---|---|---|---|---|
> | M001 | Paracetamol 500mg | Pain | 45.00 | 120 | FALSE |
> | M002 | Amoxicillin 250mg | Antibiotic | 180.50 | 35 | TRUE |
> | M003 | Cetirizine 10mg | Allergy | 95.00 | 60 | FALSE |
> | M004 | Ibuprofen 400mg | Pain | 75.00 | 15 | FALSE |
> | M005 | Salbutamol inhaler | Asthma | 260.00 | 8 | TRUE |
> | M006 | Loratadine 10mg | Allergy | 110.00 | 0 | FALSE |
> | M007 | Omeprazole 20mg | Stomach | 150.00 | 42 | TRUE |

Give the output from this SQL query:

SELECT MedID, StockLevel
FROM MEDICINE
WHERE NeedsPrescription = TRUE
ORDER BY StockLevel;

**Mark points**

- 1 mark: only the fields MedID and StockLevel shown
- 1 mark: correct three records: M002, M005, M007 (and no others)
- 1 mark: in ascending order of StockLevel: M005 8, M002 35, M007 42

**Model answer**

Step 1, rows where NeedsPrescription is TRUE: M002, M005, M007.
Step 2, keep only MedID and StockLevel.
Step 3, ORDER BY with no ASC or DESC means **ascending**.

| MedID | StockLevel |
|---|---|
| M005 | 8 |
| M002 | 35 |
| M007 | 42 |

## 4. Write / Give [3 marks]
*P2 style, syllabus 9*

> A pharmacy in Curepipe stores data about its medicines in a database table called MEDICINE.
> 
> | MedID | MedName | Category | Price | StockLevel | NeedsPrescription |
> |---|---|---|---|---|---|
> | M001 | Paracetamol 500mg | Pain | 45.00 | 120 | FALSE |
> | M002 | Amoxicillin 250mg | Antibiotic | 180.50 | 35 | TRUE |
> | M003 | Cetirizine 10mg | Allergy | 95.00 | 60 | FALSE |
> | M004 | Ibuprofen 400mg | Pain | 75.00 | 15 | FALSE |
> | M005 | Salbutamol inhaler | Asthma | 260.00 | 8 | TRUE |
> | M006 | Loratadine 10mg | Allergy | 110.00 | 0 | FALSE |
> | M007 | Omeprazole 20mg | Stomach | 150.00 | 42 | TRUE |

(a) Write an SQL query to count how many medicines are out of stock (stock level of 0). [2]
(b) Give the result of this query: SELECT SUM(StockLevel) FROM MEDICINE WHERE Category = 'Allergy'; [1]

**Mark points**

- (a) 1 mark: SELECT COUNT(MedID) FROM MEDICINE (accept COUNT(*))
- (a) 1 mark: WHERE StockLevel = 0
- (b) 1 mark: 60

**Model answer**

**(a)**

~~~
SELECT COUNT(MedID)
FROM MEDICINE
WHERE StockLevel = 0;
~~~

This gives 1 (Loratadine 10mg).

**(b)** The Allergy rows are Cetirizine (60) and Loratadine (0), so the sum is **60**.

## 5. Describe [6 marks]
*P2 style, syllabus 9*

> A pharmacy in Curepipe stores data about its medicines in a database table called MEDICINE.
> 
> | MedID | MedName | Category | Price | StockLevel | NeedsPrescription |
> |---|---|---|---|---|---|
> | M001 | Paracetamol 500mg | Pain | 45.00 | 120 | FALSE |
> | M002 | Amoxicillin 250mg | Antibiotic | 180.50 | 35 | TRUE |
> | M003 | Cetirizine 10mg | Allergy | 95.00 | 60 | FALSE |
> | M004 | Ibuprofen 400mg | Pain | 75.00 | 15 | FALSE |
> | M005 | Salbutamol inhaler | Asthma | 260.00 | 8 | TRUE |
> | M006 | Loratadine 10mg | Allergy | 110.00 | 0 | FALSE |
> | M007 | Omeprazole 20mg | Stomach | 150.00 | 42 | TRUE |

Describe three different validation checks that could be used on fields in the MEDICINE table. For each check, name the field and explain what the check would stop being entered.

**Mark points**

- 1 mark for a correctly named check on a suitable field, 1 mark for what it stops, max 3 checks (6 marks). Each check must be a different type:
- Range check on Price: must be greater than 0 (and below a sensible maximum), stops negative or zero prices
- Range check on StockLevel: must be 0 or more, stops negative stock
- Type check on StockLevel: must be an integer, stops letters or decimals
- Format check on MedID: one letter M followed by 3 digits, stops IDs such as 'X12' or '0001'
- Length check on MedID: exactly 4 characters, stops IDs that are too long or short
- Presence check on MedName: must not be left blank, stops a medicine being saved with no name
- Do not award a check if the field chosen does not suit it

**Model answer**

- **Range check** on **Price**: the price must be greater than 0. This stops a negative or zero price being entered by mistake.
- **Format check** on **MedID**: it must be the letter M followed by three digits. This stops IDs like "MED5" or "1234" that break the pattern.
- **Presence check** on **MedName**: the field cannot be left empty. This stops a medicine being saved without a name, which staff would not be able to find.
