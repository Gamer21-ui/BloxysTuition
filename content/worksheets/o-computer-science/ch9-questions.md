# o-computer-science chapter 9: practice questions
Total: 20 marks. Answer every part. Marks for each part are in [brackets].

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

**1.** (a) State the number of fields and the number of records in the table MEDICINE. [2]
(b) Identify the most suitable primary key and give a reason for your choice. [2] **[4]**

**2.** Write an SQL query to show the name and price of all medicines in the Pain category that have a stock level below 50. The results should be shown with the most expensive first. **[4]**

**3.** Give the output from this SQL query:

SELECT MedID, StockLevel
FROM MEDICINE
WHERE NeedsPrescription = TRUE
ORDER BY StockLevel; **[3]**

**4.** (a) Write an SQL query to count how many medicines are out of stock (stock level of 0). [2]
(b) Give the result of this query: SELECT SUM(StockLevel) FROM MEDICINE WHERE Category = 'Allergy'; [1] **[3]**

**5.** Describe three different validation checks that could be used on fields in the MEDICINE table. For each check, name the field and explain what the check would stop being entered. **[6]**

---
Real past papers and mark schemes: https://www.cambridgeinternational.org/programmes-and-qualifications/cambridge-o-level-computer-science-2210/past-papers/