import "server-only";

// Hints for the break plan week 1 problems. Each hint gets closer, none gives the answer.
export const HINTS_W1: Record<string, string[]> = {
  "c1-decl": [
    "C89 (what -ansi means) has a rule about where declarations may go inside a block.",
    "In C89, all declarations in a block come before the first statement. Find the first statement in main.",
    "Line 6 is a statement (a function call). Is anything declared after it?",
  ],
  "c1-intdiv": [
    "Look at the types on the right of = before the value is stored in d.",
    "7 and 2 are both ints, so 7 / 2 is integer division. What does it throw away?",
    "Work out 7 / 2 as an int first, then store it in a double, then multiply by 2. %.1f prints one decimal place.",
  ],
  "c1-build-warn": [
    "Fix one warning at a time, starting with the first one gcc prints; later warnings are sometimes caused by earlier ones.",
    "Look for: a missing header, a comment style C89 doesn't have, a declaration in the wrong place, a function that says it returns int but doesn't, a printf format that doesn't match its argument's type, and a variable nobody uses.",
    "i < strlen(s) compares an int with a size_t (unsigned); -Wall may not catch it but -Wextra will. Either loop until s[i] is '\\0' or declare i with a matching type.",
  ],
  "c1-trace": [
    "Draw a box for a and a box for b, with arrows for where p and q point. Update the drawing after each line.",
    "*p = *q + 1 writes into whatever p points at, using the value q points at.",
    "p = q moves the arrow, not a value. After it, both pointers point at the same box, so the last line changes that box only.",
  ],
  "c1-ptr-diff": [
    "Subtracting two pointers into the same array gives a count of something. Bytes, or elements?",
    "Pointer arithmetic is always in elements: the compiler divides the byte difference by sizeof(int).",
    "p points at index 2 and q at index 7.",
  ],
  "c1-build-ptrkit": [
    "Loop with a pointer: for (p = a; p < a + n; p++). The end pointer a + n is one past the last element, which is allowed to point at but not to read.",
    "For reverse, start lo = a and hi = a + n - 1; swap *lo and *hi while lo < hi. Check what happens when n is 0 before you compute a + n - 1.",
    "find_max returns a pointer so the caller can change or locate the element, not just read its value. Keep a pointer best and compare *p > *best.",
  ],
  "c1-strbuf": [
    "sizeof and strlen measure different things. One is fixed when the program is compiled.",
    "sizeof(s) is the size of the whole array s, however much of it the string uses.",
    "strlen counts characters up to, but not including, the '\\0'. Count the letters in Bloxy.",
  ],
  "c1-build-strings": [
    "Every function walks the string until it reaches '\\0'. Write my_strlen first, then use it in my_strdup.",
    "my_strcpy must copy the '\\0' too. A loop that stops before copying it leaves the copy unterminated.",
    "my_strcmp: walk both strings while the characters are equal and not '\\0', then return the difference of the two characters where they stop. Compare as unsigned char to match the real strcmp.",
  ],
  "c1-leak": [
    "Count how many blocks are malloc'd and how many are freed. Which pointers still exist at the end?",
    "Each time round the loop, p is overwritten. What happens to the block p pointed at before?",
    "Only the last block is freed. The others have no pointer left to them, which is what 'definitely lost' means. How big is each one?",
  ],
  "c1-uaf": [
    "free(a) releases the block, but it doesn't change any pointer except by convention. b still holds the same address.",
    "Setting a = NULL is safe: it changes the pointer variable, it doesn't touch the freed block.",
    "Find the line that reads through a pointer to the freed block. valgrind would call it an 'Invalid read'.",
  ],
  "c1-build-join": [
    "Work out the total length first: strlen(a) + strlen(sep) + strlen(b), plus 1 for the '\\0'. malloc once.",
    "Copy a to the start, then sep right after it, then b. A pointer that you move forward after each copy saves you computing offsets.",
    "For join_all, add up all the word lengths and (n - 1) separators first. Handle n == 0 before you do n - 1.",
  ],
  "m1-index": [
    "When you multiply powers of the same base, add the exponents.",
    "When you divide, subtract the exponents. So the whole thing is 2 to the power (3 + 5 - 4).",
    "Now work out that power of 2.",
  ],
  "m1-frac": [
    "A power of 1/3 means the cube root. A power of 2/3 means cube root, then square.",
    "What number cubed gives 8?",
    "Square that number.",
  ],
  "m1-log2": [
    "log2(x) asks: 2 to what power gives x?",
    "Keep doubling from 1: 1, 2, 4, 8, ... and count the doublings.",
    "1024 bytes is a kibibyte. It's 2 to a power you've seen many times.",
  ],
  "m1-loglaw": [
    "log(a) + log(b) = log(a x b), for the same base.",
    "So this is log10 of a single number. Which?",
    "10 to what power gives that number?",
  ],
  "m1-logpow": [
    "log(a^n) = n x log(a).",
    "So this is 5 x log2(8).",
    "2 to what power gives 8?",
  ],
  "m1-cob": [
    "Change of base: log2(x) = ln(x) / ln(2), or log10(x) / log10(2).",
    "Do the division on your calculator and round to 2 decimal places at the end, not before.",
    "Sanity check: 2^6 = 64 and 2^7 = 128, so the answer is between 6 and 7.",
  ],
  "m1-bsearch": [
    "Each comparison halves the number of candidates. How many halvings take 1 000 000 down to 1?",
    "That's log2(1 000 000). You don't need it exactly: find the power of 2 just above 1 000 000.",
    "2^10 is about a thousand, so 2^20 is about a million. Check whether 2^19 is enough.",
  ],
  "m1-solve": [
    "Write 32 as a power of 2 first.",
    "Then use the index law for multiplying powers of the same base.",
    "Once both sides are 2 to some power, the exponents must be equal.",
  ],
};
