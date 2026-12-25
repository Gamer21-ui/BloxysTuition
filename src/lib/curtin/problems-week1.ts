import type { Problem } from "./types";

// Break plan week 1 (Mon 28 Dec 2026 to Sat 2 Jan 2027): extra C problems and the daily maths problems.
// Keys, XP and answers are in supabase/migrations/0053_curtin_week1.sql; hints in hints-week1.ts (server only).

const P = (p: Omit<Problem, "hints"> & { hints?: number }): Problem => ({ hints: 3, ...p });

export const PROBLEMS_W1: Problem[] = [
  // ---------------------------------------------------------------- day 1: strict C
  P({
    key: "c1-decl", unit: "COMP2002", topic: "c-ansi", kind: "answer", xp: 15, format: "a line number",
    title: "Which line breaks C89?",
    prompt: `You compile this with \`gcc -Wall -ansi -pedantic\`:

\`\`\`
 1  #include <stdio.h>
 2
 3  int main(void)
 4  {
 5      int total = 0;
 6      printf("start\\n");
 7      int i;
 8      for (i = 0; i < 3; i++)
 9          total += i;
10      printf("%d\\n", total);
11      return 0;
12  }
\`\`\`

Which line number does gcc warn about?`,
  }),
  P({
    key: "c1-intdiv", unit: "COMP2002", topic: "c-ansi", kind: "answer", xp: 15, format: "a number",
    title: "Integer division into a double",
    prompt: `\`\`\`
double d = 7 / 2;
printf("%.1f\\n", d * 2);
\`\`\`

What does it print?`,
  }),
  P({
    key: "c1-build-warn", unit: "COMP2002", topic: "c-ansi", kind: "build", xp: 40,
    title: "Warning hunt",
    prompt: `Type this program in **exactly** as it is (don't fix anything yet) and compile it with \`gcc -Wall -ansi -pedantic\`:

\`\`\`
#include <stdio.h>

int count_vowels(char *s)
{
    int n = 0, i;
    for (i = 0; i < strlen(s); i++) {
        char c = s[i];
        if (c == 'a' || c == 'e' || c == 'i' || c == 'o' || c == 'u')
            n++;
    }
}

int main(void)
{
    char word[] = "bloxyacademy";
    // count the vowels
    int unused;
    long big = 100000;
    printf("%d vowels, %d\\n", count_vowels(word), big);
    return 0;
}
\`\`\`

Fix it until it compiles with **zero warnings** and prints the right count. Commit it with the original as \`warn-before.c\` and your fix as \`warn-after.c\`.

In your note: list **every** warning gcc gave, what it meant, and how you fixed it. One of the bugs doesn't give a warning on every compiler, so run the fixed program and check the count is right.`,
  }),

  // ---------------------------------------------------------------- day 2: pointers
  P({
    key: "c1-trace", unit: "COMP2002", topic: "c-pointers", kind: "answer", xp: 20, format: "a number",
    title: "Trace the pointers",
    prompt: `\`\`\`
int a = 3, b = 7;
int *p = &a, *q = &b;

*p = *q + 1;
p = q;
*p = *p * 2;
printf("%d\\n", a + b);
\`\`\`

What does it print? Draw the two boxes and the arrows after each line.`,
  }),

  // ---------------------------------------------------------------- day 3: pointer arithmetic
  P({
    key: "c1-ptr-diff", unit: "COMP2002", topic: "c-pointers", kind: "answer", xp: 15, format: "a number",
    title: "Subtracting pointers",
    prompt: `\`\`\`
int a[10];
int *p = &a[2];
int *q = &a[7];
printf("%d\\n", (int) (q - p));
\`\`\`

An int is 4 bytes. What does it print?`,
  }),
  P({
    key: "c1-build-ptrkit", unit: "COMP2002", topic: "c-pointers", kind: "build", xp: 50,
    title: "Array tools with no square brackets",
    prompt: `Write \`ptrkit.c\` with these three functions. Inside them you may **not** use \`[ ]\` at all, only pointers:

- \`long sum(const int *a, int n)\`: the total of the n ints.
- \`void reverse(int *a, int n)\`: reverses the array in place (two pointers walking towards each other).
- \`int *find_max(int *a, int n)\`: returns a **pointer to** the biggest element, or \`NULL\` when n is 0.

\`main\` tests each one on: an empty array, one element, an even length and an odd length, and prints PASS or FAIL per test. Use \`find_max\`'s pointer to set the biggest element to 0, then print the array to prove it pointed into the real array.

Compile with \`-Wall -ansi -pedantic\`, zero warnings. In your note: why \`find_max\` returns a pointer and not the value.`,
  }),

  // ---------------------------------------------------------------- day 4: strings
  P({
    key: "c1-strbuf", unit: "COMP2002", topic: "c-strings", kind: "answer", xp: 20, format: "a number",
    title: "sizeof vs strlen",
    prompt: `\`\`\`
char s[20] = "Bloxy";
printf("%lu\\n", (unsigned long) (sizeof(s) + strlen(s)));
\`\`\`

What does it print?`,
  }),
  P({
    key: "c1-build-strings", unit: "COMP2002", topic: "c-strings", kind: "build", xp: 60,
    title: "Your own string library",
    prompt: `Write \`mystr.h\` and \`mystr.c\` **without including string.h**:

- \`size_t my_strlen(const char *s)\`
- \`char *my_strcpy(char *dst, const char *src)\` (returns dst, like the real one)
- \`int my_strcmp(const char *a, const char *b)\` (negative, 0 or positive, like the real one)
- \`char *my_strdup(const char *s)\` (a malloc'd copy, \`NULL\` if malloc fails; the caller frees it)

\`test.c\` checks each against the real \`string.h\` version (you may include string.h in the test file only) on: \`""\`, \`"a"\`, \`"hello"\`, and for strcmp \`"abc"\` vs \`"abd"\`, \`"ab"\` vs \`"abc"\`. valgrind: 0 bytes lost.

In your note: what would go wrong if \`my_strdup\` did \`malloc(my_strlen(s))\` (no + 1), and how you'd catch it.`,
  }),

  // ---------------------------------------------------------------- day 5: memory
  P({
    key: "c1-leak", unit: "COMP2002", topic: "c-memory", kind: "answer", xp: 25, format: "a number of bytes",
    title: "How much leaks?",
    prompt: `\`\`\`
int i;
char *p = NULL;

for (i = 0; i < 5; i++)
    p = malloc(16);
free(p);
\`\`\`

\`valgrind --leak-check=full\` reports some bytes as "definitely lost". How many bytes?`,
  }),
  P({
    key: "c1-uaf", unit: "COMP2002", topic: "c-memory", kind: "answer", xp: 20, format: "a line number",
    title: "Find the use after free",
    prompt: `(The \`#include\` lines are left out.)

\`\`\`
 1  char *make(void)
 2  {
 3      char *s = malloc(6);
 4      strcpy(s, "hello");
 5      return s;
 6  }
 7
 8  int main(void)
 9  {
10      char *a = make();
11      char *b = a;
12      free(a);
13      a = NULL;
14      printf("%c\\n", b[0]);
15      return 0;
16  }
\`\`\`

Which line reads memory that has already been freed?`,
  }),

  // ---------------------------------------------------------------- day 6: review build
  P({
    key: "c1-build-join", unit: "COMP2002", topic: "c-memory", kind: "build", xp: 60,
    title: "Week 1 mini exam: join",
    prompt: `Time yourself: **45 minutes**, notes closed, then you may open them to fix things (say in your note what you had to look up).

Write \`char *join(const char *a, const char *sep, const char *b)\` that returns a **new malloc'd string** \`a + sep + b\`. For example \`join("Curtin", ", ", "Mauritius")\` gives \`"Curtin, Mauritius"\`. Use your own \`my_strlen\` and \`my_strcpy\` from Thursday, not string.h.

Then \`char *join_all(char **words, int n, const char *sep)\` that joins n words with sep between them (\`n == 0\` gives \`""\`, still malloc'd).

\`main\` tests: empty strings, an empty separator, one word, three words. Every result is freed; valgrind shows 0 bytes lost and 0 errors. Compile with \`-Wall -ansi -pedantic\`.`,
  }),

  // ---------------------------------------------------------------- the 20 minutes of maths
  P({
    key: "m1-index", unit: "COMP3010", topic: "maths-logs", kind: "answer", xp: 10, format: "a number",
    title: "Index laws",
    prompt: "Without a calculator: what is `2^3 x 2^5 / 2^4`? (Type it as a plain number.)",
  }),
  P({
    key: "m1-frac", unit: "COMP3010", topic: "maths-logs", kind: "answer", xp: 15, format: "a number",
    title: "Fractional powers",
    prompt: "Without a calculator: what is `8^(2/3)` (8 to the power two thirds)?",
  }),
  P({
    key: "m1-log2", unit: "COMP3010", topic: "maths-logs", kind: "answer", xp: 10, format: "a number",
    title: "log base 2",
    prompt: "What is `log2(1024)`, the log base 2 of 1024? (This number shows up everywhere in computing.)",
  }),
  P({
    key: "m1-loglaw", unit: "COMP3010", topic: "maths-logs", kind: "answer", xp: 15, format: "a number",
    title: "Adding logs",
    prompt: "Without a calculator: what is `log10(20) + log10(5)`?",
  }),
  P({
    key: "m1-logpow", unit: "COMP3010", topic: "maths-logs", kind: "answer", xp: 15, format: "a number",
    title: "A log of a power",
    prompt: "Without a calculator: what is `log2(8^5)`?",
  }),
  P({
    key: "m1-cob", unit: "COMP3010", topic: "maths-logs", kind: "answer", xp: 15, format: "a decimal, 2 places",
    title: "Change of base",
    prompt: "Your calculator only has `ln` and `log` (base 10). Work out `log2(100)` to **2 decimal places**.",
  }),
  P({
    key: "m1-bsearch", unit: "COMP3010", topic: "maths-logs", kind: "answer", xp: 20, format: "a whole number",
    title: "Binary search steps",
    prompt: "A sorted array holds **1 000 000** numbers. Binary search halves the range at each step. In the worst case, how many comparisons does it need to find a value (or decide it isn't there)?",
  }),
  P({
    key: "m1-solve", unit: "COMP3010", topic: "maths-logs", kind: "answer", xp: 15, format: "a number",
    title: "Solve for x",
    prompt: "Solve `2^x = 32 x 2^3`. What is x?",
  }),
];
