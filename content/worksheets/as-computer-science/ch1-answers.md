# Answer scheme
**AS Level Computer Science (9618) · Chapter 1: Information representation**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Convert [2 marks]
*P1 style, syllabus 1.1*

Convert the denary number -45 into an 8-bit two's complement binary number. Show your working.

**Mark points**

- 1 mark: correct positive binary for 45: 00101101
- 1 mark: correct two's complement answer: 11010011
- Accept the method 'flip the bits and add 1' or the method -128 + 83

**Model answer**

Method: write +45 in binary, then flip every bit and add 1.

+45 = 32 + 8 + 4 + 1 = **00101101**
Flip the bits: 11010010
Add 1: **11010011**

Check: -128 + 64 + 16 + 2 + 1 = -128 + 83 = **-45**. Correct.

## 2. Explain [3 marks]
*P1 style, syllabus 1.1*

Add the two 8-bit two's complement numbers 01011010 and 01000111. Give the 8-bit result and explain what has happened.

**Mark points**

- 1 mark: correct result 10100001
- 1 mark: the result reads as a negative number (-95) / MSB is 1
- 1 mark: overflow has occurred, because the true answer (161) is larger than +127, the largest value 8-bit two's complement can store / two positive numbers have given a negative result

**Model answer**

Working (column by column, carrying 1s):

      01011010   (+90)
    + 01000111   (+71)
      --------
      10100001

Result: **10100001**.

What happened: the MSB of the result is 1, so in two's complement it reads as -128 + 33 = **-95**. Adding two positive numbers has given a negative answer. This is **overflow**: the correct answer, 161, is bigger than **+127**, the largest number 8-bit two's complement can hold, so it cannot be stored in the available bits.

## 3. Calculate [3 marks]
*P1 style, syllabus 1.2*

> Kavish takes photographs for a bakery in Port Louis. Each photograph is a bitmap of 2048 pixels wide by 1024 pixels high, with a colour depth of 24 bits.

Calculate the file size of one photograph in mebibytes (MiB). Ignore the file header. Show your working.

**Mark points**

- 1 mark: number of pixels: 2048 x 1024 (= 2 097 152 / 2^21)
- 1 mark: multiply by 24 bits and divide by 8 (= 6 291 456 bytes)
- 1 mark: divide by 1024 x 1024 to get 6 MiB
- Correct answer with no working: 1 mark only

**Model answer**

Formula: file size = width x height x colour depth (bits).

1. Pixels: 2048 x 1024 = 2^11 x 2^10 = 2^21 pixels
2. Bits: 2^21 x 24 bits. 24 bits = 3 bytes, so bytes = 2^21 x 3 = 6 291 456 bytes
3. MiB: 1 MiB = 2^20 bytes, so 2^21 x 3 / 2^20 = 2 x 3 = **6 MiB**

Tip: with no calculator, write the dimensions as powers of 2 and the division becomes easy.

## 4. Explain [3 marks]
*P1 style, syllabus 1.2*

> Kavish takes photographs for a bakery in Port Louis. Each photograph is a bitmap of 2048 pixels wide by 1024 pixels high, with a colour depth of 24 bits.

The bakery also needs a logo that will be printed on small paper bags and on a large shop sign. Explain why the logo should be a vector graphic rather than a bitmap.

**Mark points**

- 1 mark: a vector graphic is stored as drawing objects with properties (e.g. coordinates, line colour, fill) in a drawing list
- 1 mark: it can be scaled/resized without losing quality / without becoming pixelated, because the shapes are recalculated
- 1 mark: the same file works for both the small bag and the large sign / file size does not grow with the printed size
- 1 mark: a logo is made of simple shapes and flat colours, which suit vectors (a bitmap would pixelate when enlarged)
- Max 3

**Model answer**

- A vector graphic is stored as a **drawing list** of **drawing objects** (shapes) with **properties** such as coordinates, line colour and fill colour.
- When it is resized, the shapes are **recalculated** from these properties, so it can be **scaled without losing quality**. A bitmap enlarged for the shop sign would become **pixelated**.
- The **same file** can be used for the small paper bag and the large sign, and its file size does not depend on how big it is printed.

## 5. Describe [6 marks]
*P1 style, syllabus 1.2, 1.3*

> The bakery website plays a 60-second mono advert. It is recorded with a sampling rate of 8000 Hz and a sampling resolution of 16 bits.

(a) Calculate the file size of the advert in kilobytes (kB). Show your working. [3]
(b) The web designer wants the advert to load quickly. Describe how the advert could be compressed and justify your choice of compression type. [3]

**Mark points**

- (a) 1 mark: 8000 x 16 x 60 (= 7 680 000 bits)
- (a) 1 mark: divide by 8 (= 960 000 bytes)
- (a) 1 mark: divide by 1000 = 960 kB
- (b) 1 mark: lossy compression chosen
- (b) 1 mark: e.g. perceptual coding removes sounds humans cannot hear / quieter sounds masked by louder ones / reduce sampling rate or resolution
- (b) 1 mark: justification: data removed permanently but listener will not notice the difference / much smaller file so it streams/loads faster / an advert does not need to be restored exactly

**Model answer**

**(a)** Formula: file size = sampling rate x sampling resolution x length.

- Bits: 8000 x 16 x 60 = 7 680 000 bits
- Bytes: 7 680 000 / 8 = 960 000 bytes
- kB: 960 000 / 1000 = **960 kB**

**(b)**

- Use **lossy** compression.
- **Perceptual coding** removes sounds that the human ear cannot hear, such as frequencies outside human hearing or quiet sounds masked by louder ones. The sampling resolution could also be reduced.
- Justification: this data is **permanently removed**, but a listener will not notice the difference in an advert, and the file becomes **much smaller** than lossless compression would make it, so it **loads faster**. The advert never needs to be restored to the exact original, so lossless is not needed.
