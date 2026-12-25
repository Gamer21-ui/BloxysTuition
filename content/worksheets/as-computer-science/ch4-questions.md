# as-computer-science chapter 4: practice questions
Total: 23 marks. Answer every part. Marks for each part are in [brackets].

**1.** Describe the fetch stage of the fetch-execute cycle. You may use register transfer notation. **[4]**

**2.** Explain how two factors can affect the performance of a computer system. **[4]**

> While a user is typing a report, the printer runs out of paper and sends an interrupt.

**3.** Describe how the processor handles this interrupt. **[5]**

> Part of the processor's instruction set:
> 
> | Instruction | Explanation |
> |---|---|
> | LDM #n | Load the number n into ACC |
> | LDD <address> | Load the contents of the given address into ACC |
> | STO <address> | Store the contents of ACC at the given address |
> | ADD <address> | Add the contents of the given address to ACC |
> | DEC ACC | Subtract 1 from ACC |
> | CMP #n | Compare the contents of ACC with the number n |
> | JPN <address> | Following a compare, jump to the address if the compare was False |
> | END | Return control to the operating system |
> 
> A program is stored in memory:
> 
> | Address | Instruction |
> |---|---|
> | 200 | LDM #0 |
> | 201 | STO 302 |
> | 202 | LDD 302 |
> | 203 | ADD 300 |
> | 204 | STO 302 |
> | 205 | LDD 301 |
> | 206 | DEC ACC |
> | 207 | STO 301 |
> | 208 | CMP #0 |
> | 209 | JPN 202 |
> | 210 | END |
> 
> Before the program runs, address 300 contains 5, address 301 contains 3 and address 302 contains 0.

**4.** (a) Trace the program. Use a trace table with the columns: Instruction address, ACC, 300, 301, 302. [5]
(b) State the purpose of the program. [1] **[6]**

> A smart home in Moka stores the on/off state of 8 lights in one byte at address 500. A 1 means the light is on. The bit with place value 8 controls the kitchen light.

**5.** (a) Write assembly language instructions to switch on the kitchen light without changing any other light. Use LDD, STO and one bitwise instruction with a binary mask. [3]
(b) The value 00010110 is logically shifted left by 2 places (LSL #2). Give the result and explain its effect on the denary value. [1] **[4]**

---
Real past papers and mark schemes: https://www.cambridgeinternational.org/programmes-and-qualifications/cambridge-international-as-and-a-level-computer-science-9618/past-papers/