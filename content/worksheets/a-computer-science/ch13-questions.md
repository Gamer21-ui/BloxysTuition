# a-computer-science chapter 13: practice questions
Total: 25 marks. Answer every part. Marks for each part are in [brackets].

> Ile Verte Buses runs routes across Mauritius. Each journey is either Express, Normal or School. For every journey the company stores the route number (for example 171), the journey type, the departure time and whether the bus has air conditioning.

**1.** (a) Write pseudocode to declare an enumerated data type, TJourneyType, for the three journey types. [1]
(b) Write pseudocode to declare a record type, TJourney, to hold the data for one journey. Use TJourneyType in your answer. [3] **[4]**

> A program contains these declarations:
> 
>     TYPE TIntPointer = ^INTEGER
>     DECLARE Score : INTEGER
>     DECLARE ScorePtr : TIntPointer

**2.** (a) State what is stored in ScorePtr after the statement ScorePtr ← @Score is executed. [1]
(b) Write a pseudocode statement that uses ScorePtr to set Score to 75. [1]
(c) Explain why a pointer is described as a non-composite data type, and give one reason why programmers use pointers. [2] **[4]**

> Lagon Bleu Hotel stores 800 guest records in a random file. Each record has a 5-digit booking number as its key. The address of a record is calculated with the hashing algorithm:
> 
>     Address ← BookingNumber MOD 1000

**3.** (a) Calculate the address for booking number 37412. [1]
(b) Booking number 52412 is added next. Explain the problem this causes. [2]
(c) Describe how a record can be found again once it has been stored using an overflow method of your choice. [2] **[5]**

> Rivière Payroll Ltd processes the monthly pay of 2000 workers in one run at the end of each month. Its sister company, Rivière Rentals, lets customers check one car's availability at any time from a website.

**4.** Justify the most suitable file organisation and access method for each company. **[4]**

> A computer stores real numbers in floating-point form using 12 bits: an 8-bit mantissa followed by a 4-bit exponent. Both are in two's complement.

**5.** (a) Convert this normalised number to denary. Show your working.
    Mantissa 01101000   Exponent 0011 [2]
(b) Convert this number to denary.
    Mantissa 10110000   Exponent 0010 [2]
(c) Write -3.75 as a normalised floating-point number in this format. Show your working. [3]
(d) Explain why 0.1 cannot be stored exactly in this format. [1] **[8]**

---
Real past papers and mark schemes: https://www.cambridgeinternational.org/programmes-and-qualifications/cambridge-international-as-and-a-level-computer-science-9618/past-papers/