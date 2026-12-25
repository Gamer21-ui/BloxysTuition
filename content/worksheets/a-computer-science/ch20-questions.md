# a-computer-science chapter 20: practice questions
Total: 36 marks. Answer every part. Marks for each part are in [brackets].

> Lagoon Ferries sells tickets for crossings between Mauritius and Rodrigues. Every ticket has a ticket ID and a base price in rupees. A return ticket also stores the return route and costs 1.8 times the base price.

**1.** (a) Write program code or pseudocode for a class Ticket with private attributes TicketID and BasePrice, a constructor, and a public method GetPrice() that returns the base price. [4]
(b) Write program code or pseudocode for a class ReturnTicket that inherits from Ticket, has a private attribute ReturnRoute, a constructor, and a method GetPrice() that returns 1.8 times the base price. [4]
(c) Explain how your answer shows polymorphism. [2] **[10]**

> A declarative program stores bus routes:
> 
>     01 route(port_louis, moka).
>     02 route(moka, flacq).
>     03 route(port_louis, quatre_bornes).
>     04 route(quatre_bornes, curepipe).
>     05 route(curepipe, mahebourg).
>     06 twostops(X, Z) :- route(X, Y), route(Y, Z).

**2.** (a) State the result(s) returned by the goal route(port_louis, Where). [2]
(b) State the result(s) returned by the goal twostops(port_louis, Z). [2]
(c) Write a recursive rule, reachable(X, Y), that is true if Y can be reached from X using one or more routes. [3] **[7]**

> Some memory locations hold these values. The index register (IX) contains 3.
> 
> | Address | Contents |
> |---|---|
> | 30 | 45 |
> | 31 | 12 |
> | 33 | 99 |
> | 45 | 7 |

**3.** (a) State the value loaded into the accumulator by each instruction:
    (i) LDM #30  (ii) LDD 30  (iii) LDI 30  (iv) LDX 30 [4]
(b) Describe relative addressing. [1] **[5]**

> A teacher at a college in Moka saves test scores in a text file, Scores.txt, one whole number per line. Some lines were typed wrongly and contain text such as 'abs'.

**4.** Write program code for a function, AverageScore, that:
- opens Scores.txt and reads every line
- ignores any line that is not a whole number, and counts how many were ignored
- outputs how many lines were ignored
- returns the average of the valid scores
The function must use exception handling so the program does not crash if the file is missing or contains no valid scores. In these cases it outputs a suitable message and returns -1. **[8]**

> Curepipe Gym stores member records in a random file, Members.dat. Each record is of type TMember, with fields Name : STRING and Points : INTEGER. A member's record is stored at the position equal to their member number.

**5.** (a) Write a pseudocode procedure, AddPoints, that takes a member number and a number of extra points as parameters, reads that member's record, adds the points and writes the updated record back to the same position. [5]
(b) Explain why random access is better than serial access for this task. [1] **[6]**

---
Real past papers and mark schemes: https://www.cambridgeinternational.org/programmes-and-qualifications/cambridge-international-as-and-a-level-computer-science-9618/past-papers/