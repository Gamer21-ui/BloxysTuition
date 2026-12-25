# Answer scheme
**O Level Computer Science (2210) · Chapter 1: Data representation**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Convert [2 marks]
*P1 style, syllabus 1.1*

Convert the denary number 179 into:
(a) an 8-bit binary number [1]
(b) a hexadecimal number [1]

**Mark points**

- 1 mark: (a) 10110011
- 1 mark: (b) B3
- Follow through: award (b) if it is the correct hex for an incorrect answer to (a)

**Model answer**

**(a)** Use the place values and take away the biggest that fits each time.

| 128 | 64 | 32 | 16 | 8 | 4 | 2 | 1 |
|---|---|---|---|---|---|---|---|
| 1 | 0 | 1 | 1 | 0 | 0 | 1 | 1 |

179 - 128 = 51, 51 - 32 = 19, 19 - 16 = 3, 3 - 2 = 1, 1 - 1 = 0.
Answer: **10110011**

**(b)** Split into nibbles: 1011 | 0011. 1011 = 8 + 2 + 1 = 11 = B, 0011 = 3.
Answer: **B3** (check: 11 × 16 + 3 = 179).

## 2. Add / Explain [4 marks]
*P1 style, syllabus 1.1*

(a) Add the binary numbers 10011101 and 01110110. Give your answer as an 8-bit binary number. [2]
(b) Explain why the 8-bit answer you gave in (a) is not correct. [2]

**Mark points**

- (a) 1 mark: 00010011
- (a) 1 mark: carry shown out of the most significant bit / 9th bit identified as 1
- (b) 1 mark: an overflow error has occurred
- (b) 1 mark: the correct result (275) is greater than 255 / the largest value that can be stored in 8 bits
- (b) 1 mark: the 9th bit / final carry cannot be stored so it is lost
- (b) Max 2

**Model answer**

**(a)** Add from the right, carrying 1 when the column makes 2 or 3.

~~~
            1 0 0 1 1 1 0 1
          + 0 1 1 1 0 1 1 0
  carry   1 1 1 1 1 1
          -----------------
          1 0 0 0 1 0 0 1 1
~~~

(Carries are made in the 3rd column from the right and every column after it.)

The 8-bit answer is **00010011**, with a 1 carried out of the 8th column.

**(b)** This is an **overflow** error. 10011101 is 157 and 01110110 is 118, so the real total is 275. The largest number 8 bits can hold is **255**, so the 9th bit (the final carry) cannot be stored and is lost. The register is left holding 19, which is wrong.

## 3. Give / Explain [4 marks]
*P1 style, syllabus 1.1*

> An 8-bit register holds the binary number 00101110.

(a) Give the 8-bit two's complement representation of the denary number -46. [1]
(b) Show the contents of the register after a logical right shift of 3 places. [1]
(c) Explain the effect of this shift on the value stored. [2]

**Mark points**

- (a) 1 mark: 11010010
- (b) 1 mark: 00000101
- (c) 1 mark: each right shift divides by 2, so 3 places divides by 8
- (c) 1 mark: the value becomes 5 not 5.75 / 46 ÷ 8 is not exact
- (c) 1 mark: because the 1s shifted off the right-hand end are lost, accuracy is lost
- (c) Max 2

**Model answer**

**(a)** 00101110 is +46 (32 + 8 + 4 + 2). Flip every bit: 11010001. Add 1: **11010010**.
Check: -128 + 64 + 16 + 2 = -46.

**(b)** Every bit moves 3 places right, 0s fill the left, and 110 falls off the right: **00000101**.

**(c)** Each right shift halves the number, so 3 shifts divide by 2 × 2 × 2 = 8. 46 ÷ 8 = 5.75, but the register now holds 5, because the bits shifted off the right-hand end are **lost**. So the result is **not accurate**.

## 4. Calculate / Explain [4 marks]
*P1 style, syllabus 1.2*

> Radio Plus in Port Louis records a 20-second mono advert. The sample rate is 8000 samples per second and the sample resolution is 16 bits.

(a) Calculate the file size of the advert in kibibytes (KiB). Show your working. [2]
(b) The station increases the sample rate. Explain two effects of this. [2]

**Mark points**

- (a) 1 mark: correct working, 8000 × 16 × 20 (= 2 560 000 bits) ÷ 8 ÷ 1024
- (a) 1 mark: 312.5 KiB
- (b) 1 mark: the file size increases (more samples are stored each second)
- (b) 1 mark: the recording is more accurate / closer to the original sound / better quality
- (b) 1 mark: takes longer to download or stream / uses more bandwidth
- (b) Max 2

**Model answer**

**(a)** Formula first: size in bits = sample rate × resolution × seconds.

- 8000 × 16 × 20 = 2 560 000 bits
- ÷ 8 = 320 000 bytes
- ÷ 1024 = **312.5 KiB**

**(b)** A higher sample rate means more samples are taken each second.

- The sound is captured **more accurately**, so it is closer to the original sound (better quality).
- More samples must be stored, so the **file size increases** and it takes longer to download or stream.

## 5. Explain [6 marks]
*P1 style, syllabus 1.3*

> Anaïs runs a cake shop in Curepipe. Her website shows large photos of her cakes and lets customers download a text file of her price list. One simple banner image has a row of pixels stored as: W W W W W W B B B W W W W (W = white, B = black).

(a) Show how run-length encoding (RLE) would store this row of pixels and explain why RLE is a lossless method. [3]
(b) Explain why Anaïs should use lossy compression for the cake photos but lossless compression for the price list. [3]

**Mark points**

- (a) 1 mark: 6W 3B 4W (or equivalent such as 6 W 3 B 4 W)
- (a) 1 mark: RLE stores each run of identical data as one copy of the value and a count
- (a) 1 mark: no data is removed so the original can be restored exactly
- (b) 1 mark: lossy removes data permanently, e.g. detail the eye is unlikely to notice / reduces colour depth or resolution
- (b) 1 mark: so the photo files are much smaller and load faster on the website
- (b) 1 mark: the text file must be restored exactly / any lost character would change prices or words, so lossless is needed
- Max 3 for each part

**Model answer**

**(a)** RLE replaces each **run** of identical values with a **count and one copy of the value**:
**6W 3B 4W**.
It is lossless because **no data is removed**: decoding "6W" gives back exactly six whites, so the **original can be restored exactly**.

**(b)**

- Photos: lossy compression **permanently removes** data the human eye is unlikely to notice (for example very similar colours or fine detail). This makes the files **much smaller**, so the cake photos load faster for customers.
- Price list: a text file must come back **exactly the same**. If lossy removed even one character, a price such as Rs 450 could become wrong, so **lossless** compression must be used.
