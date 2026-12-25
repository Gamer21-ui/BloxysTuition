# Quick notes
**AS Level Computer Science (9618) · Chapter 1: Information representation**

**Must-know definitions**

- **Two's complement range** for n bits: -2^(n-1) to 2^(n-1) - 1. For 8 bits that is -128 to +127.
- **Overflow**: the result of a calculation is too large to be stored in the number of bits available.
- **Hexadecimal** is used as a shorthand for binary because it is shorter and easier for people to read, so fewer mistakes are made (colour codes, MAC addresses, memory dumps, error codes).
- **Character set**: all the characters a computer can represent, each with a unique binary code.
- **Stereo** sound stores 2 channels, so it is double the size of the same mono recording.

**Common mistakes**

- Mixing kB (1000 bytes) and KiB (1024 bytes). Use the unit the question asks for.
- Writing BCD as pure binary: 59 in BCD is 0101 1001, in binary it is 00111011.
- Saying lossy compression "lowers quality" without saying data is **permanently removed**.
- Forgetting that a real file also has a **header**, so it is bigger than the calculation.

**Exam technique**

- Subtraction in two's complement: turn the second number negative, then **add**.
- Overflow check: two positives giving an MSB of 1 (or two negatives giving an MSB of 0) means overflow.
- File size: write the formula, substitute, then divide by 8, then by 1024 for each step up (KiB, MiB).
- RLE can make a file **larger** when there are few repeated runs, because every single value still needs a count.
