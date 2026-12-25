# as-computer-science chapter 11: practice questions
Total: 25 marks. Answer every part. Marks for each part are in [brackets].

> The variable Place is assigned the value "Grand Baie".

**1.** State the value returned by each expression.
(a) LENGTH(Place)
(b) MID(Place, 7, 4)
(c) MOD(17, 5)
(d) DIV(17, 5) **[4]**

>     PROCEDURE Change(BYVAL A : INTEGER, BYREF B : INTEGER)
>         A ← A + 10
>         B ← B + 10
>     ENDPROCEDURE
> 
>     X ← 1
>     Y ← 2
>     CALL Change(X, Y)
>     OUTPUT X, " ", Y

**2.** State the output of this pseudocode and explain why it is produced. **[4]**

> A school in Vacoas gives each locker a code. A valid code is exactly 6 characters long: the first 2 characters are upper case letters (A to Z) and the last 4 are digits (0 to 9), for example KB2041.

**3.** Write pseudocode for a function IsValidCode() that takes a code as a parameter and returns TRUE if the code is valid and FALSE otherwise. **[6]**

**4.** A program asks the user for a PIN and keeps asking until a 4-digit PIN is entered. Explain why a REPEAT ... UNTIL loop is more suitable than a FOR loop for this task. **[2]**

> A bike rental shop in Flic en Flac records each rental as one line in the text file Rentals.txt. Each line holds a bike ID, a comma, then the number of whole hours rented, for example:
> 
>     BK07,3
>     BK12,10
>     BK03,5
> 
> Bikes cost Rs 150 per hour. The file contains at least one line.

**5.** Write pseudocode for a procedure RentalReport() that:
- reads every line of Rentals.txt
- separates the bike ID and the hours
- outputs the bike ID and the income for that rental
- after the whole file has been read, outputs the total income and the bike ID of the rental with the most hours. **[9]**

---
Real past papers and mark schemes: https://www.cambridgeinternational.org/programmes-and-qualifications/cambridge-international-as-and-a-level-computer-science-9618/past-papers/