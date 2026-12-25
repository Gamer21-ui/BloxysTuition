# as-computer-science chapter 10: practice questions
Total: 23 marks. Answer every part. Marks for each part are in [brackets].

> A phone repair shop in Curepipe stores, for each repair: the customer's phone number (for example 57123456), the repair cost in rupees (for example 1250.50), whether the repair is finished, and the date the phone was booked in.

**1.** State the most appropriate data type for each of the four items. Justify your choice for the phone number. **[4]**

**2.** Write pseudocode to declare a record type RepairRecord with the fields Phone, Cost, Repaired and DateIn, and a global array Repairs that can hold 100 of these records. **[3]**

> The global array Repairs[1:100] of RepairRecord holds the shop's 100 repairs. Each record has the fields Phone (STRING), Cost (REAL), Repaired (BOOLEAN) and DateIn (DATE).

**3.** Write pseudocode for a function FindRepair() that takes a phone number as a parameter and performs a linear search of Repairs. It returns the index of the first record with that phone number, or -1 if there is none. The search must stop as soon as the phone number is found. **[6]**

**4.** Write pseudocode for a procedure SaveUnrepaired() that writes the phone number of every repair that is not finished to a new text file ToDo.txt, one per line. After closing the file, it outputs how many phone numbers were written. **[5]**

> A stack is implemented using a 1D array Stack[1:5] and a variable TopPointer. TopPointer is 0 when the stack is empty and points to the top item otherwise. The array starts empty.

**5.** (a) The following operations are carried out in order: PUSH 'A', PUSH 'B', POP, PUSH 'C', PUSH 'D', POP. Give the value returned by each POP, the final value of TopPointer, and the contents of Stack[1] to Stack[3] after the operations. [4]
(b) State how the removal of items from a queue differs from a stack. [1] **[5]**

---
Real past papers and mark schemes: https://www.cambridgeinternational.org/programmes-and-qualifications/cambridge-international-as-and-a-level-computer-science-9618/past-papers/