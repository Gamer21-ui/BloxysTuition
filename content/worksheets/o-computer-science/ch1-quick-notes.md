# Quick notes
**O Level Computer Science (2210) · Chapter 1: Data representation**

**Must-know definitions**

- **Overflow**: the result of a calculation is too large to fit in the number of bits available (for 8 bits, anything over 255).
- **8-bit two's complement range**: -128 to +127. The most significant bit (MSB) is worth -128.
- **Character set**: all the characters a computer can represent, each with its own unique binary code.
- **Hexadecimal uses**: HTML colour codes, MAC addresses, IPv6 addresses, error codes. Hex is used because it is shorter and easier for humans to read than binary, so fewer mistakes are made.
- **Sound file size (bits)** = sample rate × sample resolution × length in seconds.

**Common mistakes**

- Saying "hex uses less memory". It does not: the computer still stores binary. Hex only helps **humans**.
- Mixing kB (1000 bytes) and KiB (1024 bytes). Use the unit in the question.
- Forgetting that a logical shift fills empty places with **0**, and that bits shifted off the end are **lost**, so a right shift can lose accuracy (odd numbers).
- Writing "lossy makes it blurry". Say data is **permanently removed** and the original cannot be restored.

**Exam technique**

- File size questions: formula, substitute, ÷ 8 for bytes, ÷ 1024 for each step up. Show every line: method marks exist.
- "Explain why the answer is wrong" after an addition: name **overflow** and say the 9th bit cannot be stored.
