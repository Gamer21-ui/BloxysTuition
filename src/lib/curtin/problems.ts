import type { Problem } from "./types";
import { PROBLEMS_W1 } from "./problems-week1";

// Practice problems. Answer problems are checked by the database (curtin_check_answer); build problems are
// programs you write and hand in with a note. Hints are in hints.ts (server only), opened one at a time.
// XP and hint counts must match curtin_problems in 0051_curtin.sql (scripts/dev/curtin-check.ts checks this).

const P = (p: Omit<Problem, "hints"> & { hints?: number }): Problem => ({ hints: 3, ...p });

const BASE: Problem[] = [
  // ---------------------------------------------------------------- COMP2006 Operating Systems
  P({
    key: "os-fcfs", unit: "COMP2006", topic: "scheduling", kind: "answer", xp: 30, format: "a number, e.g. 6.5",
    title: "FCFS average waiting time",
    prompt: `Four processes arrive at a single CPU:

| Process | Arrival | Burst |
|---|---|---|
| P1 | 0 | 8 |
| P2 | 1 | 4 |
| P3 | 2 | 9 |
| P4 | 3 | 5 |

Using **First Come First Served**, what is the **average waiting time**? Draw the Gantt chart on paper first.`,
  }),
  P({
    key: "os-sjf", unit: "COMP2006", topic: "scheduling", kind: "answer", xp: 30, format: "a number",
    title: "SJF (non-preemptive) average waiting time",
    prompt: `Same four processes as the FCFS problem (P1 0/8, P2 1/4, P3 2/9, P4 3/5, as arrival/burst).

Using **non-preemptive Shortest Job First**, what is the **average waiting time**?`,
  }),
  P({
    key: "os-rr", unit: "COMP2006", topic: "scheduling", kind: "answer", xp: 40, format: "a number",
    title: "Round Robin, quantum 4",
    prompt: `Same four processes again (P1 0/8, P2 1/4, P3 2/9, P4 3/5).

Using **Round Robin with a time quantum of 4**, what is the **average waiting time**?

Convention: when a process's quantum ends at the same moment new processes have arrived, the new arrivals join the ready queue **before** the process that was just preempted.`,
  }),
  P({
    key: "os-fork-count", unit: "COMP2006", topic: "processes", kind: "answer", xp: 25, format: "a number",
    title: "How many lines does this print?",
    prompt: `\`\`\`
fork();
fork();
fork();
printf("hi\\n");
\`\`\`

Assume every \`fork()\` succeeds. How many times is \`hi\` printed?`,
  }),
  P({
    key: "os-fork-logic", unit: "COMP2006", topic: "processes", kind: "answer", xp: 35, format: "a number",
    title: "fork() inside a condition",
    prompt: `\`\`\`
if (fork() && fork()) {
    fork();
}
printf("x\\n");
\`\`\`

Every \`fork()\` succeeds. Remember \`&&\` stops early when the left side is false, and \`fork()\` returns 0 in the child. How many times is \`x\` printed?`,
  }),
  P({
    key: "os-fifo", unit: "COMP2006", topic: "replacement", kind: "answer", xp: 30, format: "a number",
    title: "FIFO page faults",
    prompt: `A process has **3 frames**, all empty at the start. It references pages in this order:

\`7 0 1 2 0 3 0 4 2 3 0 3 2\`

With **FIFO** replacement, how many **page faults** happen (count the first three loads too)?`,
  }),
  P({
    key: "os-lru", unit: "COMP2006", topic: "replacement", kind: "answer", xp: 35, format: "a number",
    title: "LRU page faults",
    prompt: `Same reference string and 3 empty frames:

\`7 0 1 2 0 3 0 4 2 3 0 3 2\`

With **LRU** (least recently used) replacement, how many **page faults** happen?`,
  }),
  P({
    key: "os-page-table", unit: "COMP2006", topic: "memory", kind: "answer", xp: 30, format: "a number (or a power of 2 like 2^10)",
    title: "How big is a flat page table?",
    prompt: `A machine uses **32-bit virtual addresses** and **4 KB pages**, with a single-level page table.

How many **entries** does one process's page table need?`,
  }),
  P({
    key: "os-build-sched", unit: "COMP2006", topic: "scheduling", kind: "build", xp: 80,
    title: "Write a scheduler simulator in C",
    prompt: `Write \`sched.c\` (ANSI C, \`gcc -Wall -ansi -pedantic\`, no warnings) that:

1. Reads processes from a text file given on the command line, one per line: \`name arrival burst\`.
2. Runs **FCFS** and **Round Robin** (quantum from a second argument).
3. Prints a text Gantt chart and each process's waiting and turnaround time, plus the averages.

Test it on the 4 processes from the FCFS problem: your program must print the averages you worked out by hand. Run it under \`valgrind\` and fix every leak.

In your note: how you stored the ready queue, one bug you hit and how you found it.`,
  }),
  P({
    key: "os-build-prodcons", unit: "COMP2006", topic: "condvars", kind: "build", xp: 80,
    title: "Producer and consumer with pthreads",
    prompt: `Write \`prodcons.c\` with a bounded buffer of 5 ints, **2 producer threads** and **2 consumer threads**.

- Producers put the numbers 1 to 20 (each) into the buffer; consumers take them out and add them up.
- Use one \`pthread_mutex_t\` and two \`pthread_cond_t\` (not full, not empty). No busy waiting.
- At the end, print the total. It must be the same every run (2 x 210 = 420).

Compile with \`gcc -Wall -ansi -pedantic -pthread\`. Then delete the mutex lock and unlock calls, run it 20 times, and see what happens to the total.

In your note: why \`pthread_cond_wait\` sits inside a \`while\`, not an \`if\`.`,
  }),

  // ---------------------------------------------------------------- COMP2002 Unix Systems Programming (C deep dive first)
  P({
    key: "c-sizeof-ptr", unit: "COMP2002", topic: "c-pointers", kind: "answer", xp: 20, format: "a number",
    title: "sizeof a pointer",
    prompt: `On a 64-bit Linux machine (like the uni lab machines):

\`\`\`
char *s = "hello";
printf("%lu\\n", (unsigned long) sizeof(s));
\`\`\`

What does it print?`,
  }),
  P({
    key: "c-sizeof-arr", unit: "COMP2002", topic: "c-pointers", kind: "answer", xp: 20, format: "a number",
    title: "sizeof an array",
    prompt: `\`\`\`
char t[] = "hello";
printf("%lu\\n", (unsigned long) sizeof(t));
\`\`\`

What does it print? (Compare with the pointer problem: this one is the reason they're different.)`,
  }),
  P({
    key: "c-ptr-arith", unit: "COMP2002", topic: "c-pointers", kind: "answer", xp: 30, format: "a number",
    title: "Pointer arithmetic",
    prompt: `\`\`\`
int a[5] = {10, 20, 30, 40, 50};
int *p = a + 1;
printf("%d\\n", *(p + 2) + p[-1]);
\`\`\`

What does it print?`,
  }),
  P({
    key: "c-build-list", unit: "COMP2002", topic: "c-memory", kind: "build", xp: 60,
    title: "A linked list with no leaks",
    prompt: `Write \`list.h\` and \`list.c\`: a singly linked list of \`char *\` strings that **owns its copies** (it mallocs each string).

Functions: \`list_create\`, \`list_push_front\`, \`list_push_back\`, \`list_remove\` (by value, first match), \`list_print\`, \`list_free\`.

Write \`main.c\` that tests every function, including removing the first, middle and last node and removing from an empty list. \`valgrind --leak-check=full\` must report **0 bytes lost** and 0 errors.

In your note: which removal case was hardest and why.`,
  }),
  P({
    key: "c-build-marks", unit: "COMP2002", topic: "c-files", kind: "build", xp: 60,
    title: "Read a CSV, sort it, write a report",
    prompt: `Write \`marks.c\` that reads a CSV file of \`name,unit,mark\` lines (you make up 15 lines).

- Store them in a \`struct\` array that grows with \`realloc\` (start with room for 4).
- Sort by mark, highest first, with \`qsort\` and your own compare function.
- Write \`report.txt\` with the sorted list and the average per unit.
- Bad lines (missing a field, mark not 0 to 100) are skipped with a message on \`stderr\`, not a crash.

In your note: how you parsed each line (\`fgets\` + \`sscanf\`? \`strtok\`?) and one bad line you tested.`,
  }),
  P({
    key: "c-build-make", unit: "COMP2002", topic: "c-tools", kind: "build", xp: 40,
    title: "Makefile and a gdb hunt",
    prompt: `Take your linked list (or marks) program and:

1. Write a proper \`Makefile\`: separate \`.o\` files, \`CFLAGS = -Wall -ansi -pedantic -g\`, a \`clean\` target, and headers listed as dependencies so changing \`list.h\` rebuilds what uses it.
2. Put an off-by-one bug in a loop on purpose (\`<=\` instead of \`<\`). Find it **only with gdb**: \`break\`, \`run\`, \`next\`, \`print\`, \`watch\`, \`bt\`.

In your note: the gdb commands you used, in order, and what each one showed you.`,
  }),
  P({
    key: "usp-dup2", unit: "COMP2002", topic: "usp-fds", kind: "answer", xp: 30, format: "exactly what ends up in the file",
    title: "Where does the output go?",
    prompt: `\`\`\`
int fd = open("out.txt", O_WRONLY | O_CREAT | O_TRUNC, 0644);
dup2(fd, 1);
close(fd);
printf("A\\n");
fprintf(stderr, "B\\n");
\`\`\`

After the program ends normally, what is inside \`out.txt\`?`,
  }),
  P({
    key: "usp-pipe-end", unit: "COMP2002", topic: "usp-pipes", kind: "answer", xp: 20, format: "0 or 1",
    title: "Which end is which?",
    prompt: `After \`int fds[2]; pipe(fds);\`, which index of \`fds\` is the **read** end?`,
  }),
  P({
    key: "usp-signals", unit: "COMP2002", topic: "usp-signals", kind: "answer", xp: 25, format: "two signal names",
    title: "The two signals you can't catch",
    prompt: `Name the **two** signals that a process can never catch, block or ignore.`,
  }),
  P({
    key: "usp-build-runner", unit: "COMP2002", topic: "usp-processes", kind: "build", xp: 70,
    title: "A command runner (the start of your shell)",
    prompt: `Write \`runner.c\`: a loop that prints a prompt, reads a line with \`fgets\`, splits it into words (\`strtok\` on spaces and tabs), then \`fork\`s; the child calls \`execvp\`, the parent \`waitpid\`s and prints \`[exit N]\` using \`WIFEXITED\` / \`WEXITSTATUS\`.

- \`exit\` quits; an empty line does nothing; a command that doesn't exist prints an error from the child (use \`perror\`) and the child exits with 127.
- No fixed limit on the number of words: grow the \`argv\` array.

In your note: what happens if you forget \`exit\` after a failed \`execvp\` in the child, and how you saw it.`,
  }),
  P({
    key: "usp-build-pipe", unit: "COMP2002", topic: "usp-pipes", kind: "build", xp: 80,
    title: "ls | wc -l by hand",
    prompt: `Write \`pipeline.c\` that runs the equivalent of \`ls -l | wc -l\` **without** \`system()\` or \`popen()\`:

- one \`pipe\`, two \`fork\`s, \`dup2\` in each child, \`execlp\` in each child;
- the parent closes both ends and waits for both children.

Then break it on purpose: leave the write end open in the parent. What does \`wc\` do, and why?

In your note: the answer to that question in your own words.`,
  }),

  // ---------------------------------------------------------------- CMPE2000 Data Communications and Network Management
  P({
    key: "net-hosts", unit: "CMPE2000", topic: "ip", kind: "answer", xp: 20, format: "a number",
    title: "Hosts in a /26",
    prompt: `How many **usable host addresses** does an IPv4 **/26** subnet have?`,
  }),
  P({
    key: "net-netaddr", unit: "CMPE2000", topic: "ip", kind: "answer", xp: 30, format: "an IPv4 address",
    title: "Find the network address",
    prompt: `A host has the address **192.168.10.77/27**. What is the **network address** of its subnet?`,
  }),
  P({
    key: "net-bcast", unit: "CMPE2000", topic: "ip", kind: "answer", xp: 30, format: "an IPv4 address",
    title: "Find the broadcast address",
    prompt: `A host has the address **10.0.5.130/25**. What is the **broadcast address** of its subnet?`,
  }),
  P({
    key: "net-nyquist", unit: "CMPE2000", topic: "physical", kind: "answer", xp: 30, format: "bits per second, e.g. 4800",
    title: "Nyquist: a noiseless channel",
    prompt: `A **noiseless** channel has a bandwidth of **3000 Hz** and uses **4 signal levels**. What is its maximum bit rate in **bits per second**?`,
  }),
  P({
    key: "net-shannon", unit: "CMPE2000", topic: "physical", kind: "answer", xp: 35, format: "bits per second (rounded is fine)",
    title: "Shannon: a noisy channel",
    prompt: `A phone line has a bandwidth of **3000 Hz** and a signal-to-noise ratio of **30 dB**. What is its Shannon capacity in **bits per second**? (Rounding to the nearest hundred is fine.)`,
  }),
  P({
    key: "net-router-layer", unit: "CMPE2000", topic: "layers", kind: "answer", xp: 15, format: "a layer number or name",
    title: "Where does a router live?",
    prompt: `At which layer of the **OSI model** does a router make its forwarding decisions?`,
  }),
  P({
    key: "net-parity", unit: "CMPE2000", topic: "datalink", kind: "answer", xp: 15, format: "0 or 1",
    title: "Even parity",
    prompt: `Using **even parity**, what parity bit is added to the 7-bit data \`1011001\`?`,
  }),
  P({
    key: "net-handshake", unit: "CMPE2000", topic: "transport", kind: "answer", xp: 20, format: "the flags of the 3 segments, in order",
    title: "The TCP three-way handshake",
    prompt: `Which **flags** are set in the three segments of a TCP connection setup, in order? (Write them like \`ABC, ABC-XYZ, XYZ\`.)`,
  }),
  P({
    key: "net-build-capture", unit: "CMPE2000", topic: "apps", kind: "build", xp: 70,
    title: "Capture and label a web visit",
    prompt: `Install Wireshark on your Bazzite PC or laptop. Start a capture, then visit one plain website.

Find and screenshot: the **DNS** query and answer, the **TCP three-way handshake**, one **HTTP or TLS** packet, and an **ARP** request if you can catch one (clear the ARP cache first).

For one packet, write down what each layer adds: Ethernet (MAC addresses), IP (addresses, TTL), TCP (ports, sequence numbers), and the application data.

In your note: the source and destination ports of the handshake and why your side's port is a big random number.`,
  }),

  // ---------------------------------------------------------------- ICTE3002 Human Computer Interface
  P({
    key: "hci-fitts", unit: "ICTE3002", topic: "hci-laws", kind: "answer", xp: 25, format: "a number of bits",
    title: "Fitts's law: index of difficulty",
    prompt: `A button is **20 px** wide and **300 px** away from the pointer. Using the Shannon form of Fitts's law, what is the **index of difficulty** in bits?`,
  }),
  P({
    key: "hci-sus", unit: "ICTE3002", topic: "hci-eval", kind: "answer", xp: 30, format: "a score out of 100",
    title: "Score a SUS questionnaire",
    prompt: `A tester answers the 10 System Usability Scale questions (1 = strongly disagree, 5 = strongly agree):

\`4, 2, 4, 2, 4, 2, 4, 2, 4, 2\` (questions 1 to 10)

What is their **SUS score**?`,
  }),
  P({
    key: "hci-contrast", unit: "ICTE3002", topic: "hci-access", kind: "answer", xp: 15, format: "a ratio, e.g. 3:1",
    title: "WCAG contrast",
    prompt: `What is the **minimum contrast ratio** WCAG 2 level **AA** asks for normal-size body text?`,
  }),
  P({
    key: "hci-build-heuristic", unit: "ICTE3002", topic: "hci-heuristics", kind: "build", xp: 70,
    title: "Heuristic evaluation of your own site",
    prompt: `Open three pages of your Bloxy Tuition site **on your phone**: the dashboard, a quiz, and the shop.

Go through Nielsen's 10 heuristics and find **at least 10 problems**. For each: the page, the heuristic it breaks, a severity from 0 to 4, and a fix.

In your note: the worst problem you found and how you'd test that your fix works.`,
  }),
  // ---------------------------------------------------------------- COMP2000 Computer Systems
  P({
    key: "cs-hex", unit: "COMP2000", topic: "cs-data", kind: "answer", xp: 15, format: "a decimal number",
    title: "Hex to decimal",
    prompt: `What is \`0x2F\` in decimal?`,
  }),
  P({
    key: "cs-twos", unit: "COMP2000", topic: "cs-data", kind: "answer", xp: 20, format: "8 bits, e.g. 10010110",
    title: "Two's complement",
    prompt: `Write **-5** as an **8-bit two's complement** number.`,
  }),
  P({
    key: "cs-float", unit: "COMP2000", topic: "cs-float", kind: "answer", xp: 35, format: "8 hex digits, e.g. 3F800000",
    title: "Encode a float",
    prompt: `Encode **5.75** as an IEEE 754 **single precision** float. Give the 32 bits as **8 hex digits**.`,
  }),
  P({
    key: "cs-cache", unit: "COMP2000", topic: "cs-memory", kind: "answer", xp: 30, format: "a number of bits",
    title: "Tag bits in a cache",
    prompt: `A **64 KB direct-mapped** cache has **32-byte lines**. Addresses are **32 bits**. How many bits is the **tag**?`,
  }),
  P({
    key: "cs-amat", unit: "COMP2000", topic: "cs-memory", kind: "answer", xp: 20, format: "nanoseconds",
    title: "Average memory access time",
    prompt: `A cache has a **1 ns** hit time, a **4%** miss rate and a **120 ns** miss penalty. What is the average memory access time in ns?`,
  }),
  P({
    key: "cs-amdahl", unit: "COMP2000", topic: "cs-cpu", kind: "answer", xp: 25, format: "a number to 2 decimal places",
    title: "Amdahl's law",
    prompt: `**75%** of a program can run in parallel. What is the best possible speedup on **8 cores**? (2 decimal places.)`,
  }),
  P({
    key: "cs-build-bits", unit: "COMP2000", topic: "cs-data", kind: "build", xp: 50,
    title: "A bits explorer in C",
    prompt: `Write \`bits.c\` (ANSI C) that reads an int from the command line and prints:

- its 32 bits, in groups of 4, and its hex;
- its negation worked out **only** with \`~x + 1\`, and checks it equals \`-x\`;
- how many bits are set (without a library function);
- whether adding 1 would overflow, checked **before** adding (signed overflow is undefined in C).

Test it with 0, 1, -1, 5, -5 and \`INT_MAX\`.

In your note: how you checked for overflow without causing it.`,
  }),
  P({
    key: "cs-build-asm", unit: "COMP2000", topic: "cs-asm", kind: "build", xp: 50,
    title: "Read your own assembly",
    prompt: `Write a recursive \`factorial\` and a loop \`sum\` in C. Compile each with \`gcc -O0 -S\` and \`gcc -O1 -S\`.

Annotate the \`.s\` files: where the arguments arrive, where the loop is, the compare and jump, the return value, and (for factorial at -O0) how the stack frame is set up and torn down. What changed at -O1?

In your note: the most surprising thing -O1 did.`,
  }),

  // ---------------------------------------------------------------- ISYS2014 Database Systems
  P({
    key: "db-cross", unit: "ISYS2014", topic: "db-relational", kind: "answer", xp: 15, format: "a number",
    title: "Size of a cross join",
    prompt: `Table A has **6** rows and table B has **7**. How many rows does \`SELECT * FROM A CROSS JOIN B\` return?`,
  }),
  P({
    key: "db-leftjoin", unit: "ISYS2014", topic: "db-sql", kind: "answer", xp: 30, format: "a number",
    title: "Count the LEFT JOIN rows",
    prompt: `\`units\` has **6** rows. \`enrolments\` has **10** rows, all for just **4** of those units (4, 3, 2 and 1 rows each).

How many rows does this return?

\`\`\`
SELECT u.code, e.student_id
FROM units u LEFT JOIN enrolments e ON e.unit_code = u.code;
\`\`\``,
  }),
  P({
    key: "db-avg-null", unit: "ISYS2014", topic: "db-sql", kind: "answer", xp: 20, format: "a number to 2 decimal places",
    title: "avg() and NULL",
    prompt: `A \`mark\` column holds: \`80, NULL, 65, NULL, 90\`. What does \`SELECT avg(mark)\` return? (2 decimal places.)`,
  }),
  P({
    key: "db-nf", unit: "ISYS2014", topic: "db-normal", kind: "answer", xp: 25, format: "1NF, 2NF or 3NF",
    title: "Which normal form breaks?",
    prompt: `\`results(student_id, unit_code, student_name, mark)\` has the key (\`student_id\`, \`unit_code\`). Every cell holds one value.

Which normal form does it break first?`,
  }),
  P({
    key: "db-acid", unit: "ISYS2014", topic: "db-tx", kind: "answer", xp: 15, format: "one ACID word",
    title: "Which ACID property?",
    prompt: `Two purchases run at the same moment. Both read a balance of 100 coins, both spend 80, and the account ends at 20 instead of refusing the second. Which **ACID** property was missing?`,
  }),
  P({
    key: "db-build-sql", unit: "ISYS2014", topic: "db-advanced", kind: "build", xp: 60,
    title: "Five real queries",
    prompt: `In a free Supabase project of your own (or Postgres on your Bazzite PC), make \`students\`, \`units\` and \`enrolments\` with keys and constraints, and add about 20 enrolments.

Write and run:

1. each unit's average mark, best first, only units with 3+ marks (\`GROUP BY\` + \`HAVING\`);
2. units nobody is enrolled in (\`LEFT JOIN\` ... \`IS NULL\`);
3. students above the overall average (a subquery);
4. each student's rank in each unit (\`rank() OVER (PARTITION BY ...)\`);
5. a view of your own choice.

In your note: the one that gave a wrong answer first, and why.`,
  }),
  P({
    key: "db-build-index", unit: "ISYS2014", topic: "db-advanced", kind: "build", xp: 50,
    title: "See an index work",
    prompt: `Make a table with **200 000** rows using \`generate_series\` (a user id and a random score). Run \`EXPLAIN ANALYZE\` on a query that finds one user's rows.

Add an index on the user id column and run it again. Record both plans (Seq Scan vs Index Scan) and both times.

In your note: the times, and one query the index would **not** help.`,
  }),

  // ---------------------------------------------------------------- COMP2005 Computing Topics (best guess)
  P({
    key: "ct-cgroups", unit: "COMP2005", topic: "ct-virt", kind: "answer", xp: 15, format: "the feature's name",
    title: "Limit a container",
    prompt: `Which **Linux kernel feature** limits how much memory and CPU a container can use?`,
  }),
  P({
    key: "ct-build-container", unit: "COMP2005", topic: "ct-virt", kind: "build", xp: 60,
    title: "Look inside a container",
    prompt: `On your Bazzite PC, start \`podman run --rm -it alpine sh\`.

- Inside, run \`ps aux\`, \`hostname\` and \`ip addr\`. Outside, find the same process with \`ps\`.
- Compare \`ls -l /proc/self/ns\` inside and outside: which namespaces differ?
- Start one with \`--memory 50m\` and run something that uses more (like \`yes | head -c 200M > /dev/null\` with a big buffer, or a small C program that mallocs in a loop). What happens?

In your note: what you saw for each, and one sentence on why a container isn't a VM.`,
  }),
  P({
    key: "ct-build-bench", unit: "COMP2005", topic: "ct-perf", kind: "build", xp: 60,
    title: "Benchmark the cache",
    prompt: `Write \`walk.c\`: fill a 4000 x 4000 int array, then sum it **row by row** and **column by column**, timing each with \`clock()\`.

Run each 5 times at \`-O0\` and \`-O2\` and report the medians in a table.

In your note: how much faster row order was, and the Computer Systems reason.`,
  }),

  // ---------------------------------------------------------------- CNCO3001 Network Systems Design
  P({
    key: "nd-vlsm", unit: "CNCO3001", topic: "nd-addressing", kind: "answer", xp: 15, format: "a prefix, e.g. /24",
    title: "Smallest subnet for 50 hosts",
    prompt: `What is the **longest prefix** (smallest subnet) that still fits **50 hosts**?`,
  }),
  P({
    key: "nd-summary", unit: "CNCO3001", topic: "nd-addressing", kind: "answer", xp: 30, format: "network/prefix",
    title: "Summarise four routes",
    prompt: `Summarise **10.4.4.0/24, 10.4.5.0/24, 10.4.6.0/24 and 10.4.7.0/24** into one route.`,
  }),
  P({
    key: "nd-series", unit: "CNCO3001", topic: "nd-process", kind: "answer", xp: 20, format: "a percentage, e.g. 98.5",
    title: "Availability in series",
    prompt: `Traffic must pass through **two** devices, each **99.5%** available. What is the availability of the path, as a percentage? (Up to 4 decimal places.)`,
  }),
  P({
    key: "nd-parallel", unit: "CNCO3001", topic: "nd-process", kind: "answer", xp: 25, format: "a percentage",
    title: "Availability in parallel",
    prompt: `**Three** web servers sit behind a load balancer; any one can serve the site. Each is **95%** available. Ignoring the load balancer, what is the site's availability as a percentage?`,
  }),
  P({
    key: "nd-acl", unit: "CNCO3001", topic: "nd-routing", kind: "answer", xp: 20, format: "allowed or denied",
    title: "Read an ACL",
    prompt: `An interface has an ACL with one line: \`permit tcp any any eq 443\`. Is an **SSH** connection (TCP port 22) through it allowed or denied?`,
  }),
  P({
    key: "nd-build-plan", unit: "CNCO3001", topic: "nd-addressing", kind: "build", xp: 70,
    title: "Address a school",
    prompt: `A school gets **172.20.0.0/22**. It needs: students 400 devices, staff 120, Wi-Fi guests 200, servers 20, cameras 30, and 4 point-to-point router links.

Make a VLSM plan, largest first: VLAN number, name, subnet, prefix, gateway, usable range and DHCP range. Then say how much space is left for growth.

In your note: which subnet was hardest to place and why.`,
  }),
  // ---------------------------------------------------------------- CNCO3003 Cloud Computing
  P({
    key: "cl-model", unit: "CNCO3003", topic: "cl-models", kind: "answer", xp: 15, format: "IaaS, PaaS or SaaS",
    title: "Which service model is Vercel?",
    prompt: `Vercel builds and runs your Next.js site: you give it code, it handles servers, scaling and HTTPS. Which **service model** is that?`,
  }),
  P({
    key: "cl-nines", unit: "CNCO3003", topic: "cl-scale", kind: "answer", xp: 25, format: "hours, 2 decimal places",
    title: "What does 99.95% allow?",
    prompt: `A provider promises **99.95%** availability. How many **hours** of downtime a year does that allow (365 days)? (2 decimal places.)`,
  }),
  P({
    key: "cl-build-docker", unit: "CNCO3003", topic: "cl-virt", kind: "build", xp: 70,
    title: "Containerise a C program",
    prompt: `Take one of your C programs and write a **multi-stage** Dockerfile (or Containerfile for Podman): compile in a \`gcc\` or \`alpine\` + \`build-base\` stage, then copy only the binary into a small final image.

Build it both ways (single stage and multi-stage) and compare the image sizes with \`podman images\`.

In your note: both sizes and why the difference is so big.`,
  }),

  // ---------------------------------------------------------------- CNCO3000 Distributed Networks
  P({
    key: "ds-lamport", unit: "CNCO3000", topic: "ds-time", kind: "answer", xp: 30, format: "a number",
    title: "Lamport clocks",
    prompt: `Process P2's Lamport clock reads **5**. A message arrives stamped **9**. Then P2 does **one local event**. What is P2's clock after that local event?`,
  }),
  P({
    key: "ds-quorum", unit: "CNCO3000", topic: "ds-replication", kind: "answer", xp: 25, format: "a number",
    title: "Quorum reads",
    prompt: `Data is stored on **N = 7** replicas and every write goes to **W = 4** of them. What's the **smallest R** (replicas read) that guarantees a read sees the latest write?`,
  }),
  P({
    key: "ds-raft", unit: "CNCO3000", topic: "ds-replication", kind: "answer", xp: 15, format: "a number",
    title: "How many failures can Raft survive?",
    prompt: `A Raft cluster has **9** servers. How many can fail while the cluster still commits new entries?`,
  }),
  P({
    key: "ds-build-echo", unit: "CNCO3000", topic: "ds-comm", kind: "build", xp: 70,
    title: "A multi-client server",
    prompt: `Extend the one-shot echo server from the notes into \`echod.c\` that serves **many clients at once**: \`fork\` a child per connection (and reap children so there are no zombies), or use \`poll\`.

Write \`echo.c\`, a client that connects, sends lines from stdin and prints the replies. Test with 3 clients at the same time.

In your note: how you avoided zombie processes, and what happens when a client disconnects mid-line.`,
  }),

  // ---------------------------------------------------------------- ISAD3000 Capstone 1
  P({
    key: "cap-risk", unit: "ISAD3000", topic: "cap-design", kind: "answer", xp: 15, format: "a number",
    title: "Score a risk",
    prompt: `A risk has a likelihood of **3** and an impact of **4** (both out of 5). What is its risk score?`,
  }),
  P({
    key: "cap-build-stories", unit: "ISAD3000", topic: "cap-agile", kind: "build", xp: 50,
    title: "Write a real backlog",
    prompt: `Pick a feature you actually want on your Bloxy site. Write **8 user stories** for it, each with 2 or 3 acceptance criteria in Given / When / Then form, a story-point estimate, and a check against INVEST.

Order them by value and draw the line where one 2-week sprint would end.

In your note: one story you had to split because it wasn't Small, and how you split it.`,
  }),

  // ---------------------------------------------------------------- COMP3010 Machine Learning
  P({
    key: "ml-mse", unit: "COMP3010", topic: "ml-regression", kind: "answer", xp: 25, format: "a number",
    title: "Mean squared error",
    prompt: `True values: **4, 6, 8, 10**. Predictions: **5, 6, 6, 10**. What is the mean squared error?`,
  }),
  P({
    key: "ml-step", unit: "COMP3010", topic: "ml-regression", kind: "answer", xp: 35, format: "a number",
    title: "One gradient descent step",
    prompt: `A model y-hat = w x + b is trained on **one** example, x = **3**, y = **12**, with loss (y-hat - y)^2. It starts at w = **2**, b = **0**, learning rate **0.05**.

What is **w** after one gradient descent step?`,
  }),
  P({
    key: "ml-sigmoid", unit: "COMP3010", topic: "ml-classify", kind: "answer", xp: 15, format: "a number",
    title: "Sigmoid at zero",
    prompt: `What is sigmoid(0), where sigmoid(z) = 1 / (1 + e^-z)?`,
  }),
  P({
    key: "ml-precision", unit: "COMP3010", topic: "ml-classify", kind: "answer", xp: 25, format: "a decimal, e.g. 0.42",
    title: "Precision",
    prompt: `A model flags students at risk of failing. Results: **TP = 30, FP = 10, FN = 20, TN = 140**. What is its **precision**?`,
  }),
  P({
    key: "ml-recall", unit: "COMP3010", topic: "ml-classify", kind: "answer", xp: 20, format: "a decimal",
    title: "Recall",
    prompt: `Same model: **TP = 30, FP = 10, FN = 20, TN = 140**. What is its **recall**?`,
  }),
  P({
    key: "ml-build-linreg", unit: "COMP3010", topic: "ml-regression", kind: "build", xp: 70,
    title: "Linear regression from scratch",
    prompt: `In Python with NumPy (no scikit-learn for the model itself), fit y = w x + b to a small public dataset (for example study hours vs scores, or engine size vs fuel use) with **gradient descent**.

Plot the loss over the iterations and the fitted line over the data. Then compare your w and b with \`np.polyfit(x, y, 1)\`.

In your note: the learning rate you used, what happened when you made it 10 times bigger, and how close you got to polyfit.`,
  }),

  // ---------------------------------------------------------------- ISAD3001 Capstone 2
  P({
    key: "cap-boundary", unit: "ISAD3001", topic: "cap-test", kind: "answer", xp: 20, format: "a number",
    title: "Boundary value analysis",
    prompt: `A mark must be between **0 and 100**. Using boundary value analysis with the values just below, on and just above each boundary, how many test values do you get?`,
  }),
  P({
    key: "cap-build-tests", unit: "ISAD3001", topic: "cap-test", kind: "build", xp: 60,
    title: "Test a real function",
    prompt: `Write unit tests for \`levelFromXp\` and \`levelProgress\` in your site's \`src/lib/xp.ts\` (a small script with \`node:assert\`, bundled with esbuild like \`scripts/dev/motivation-check.ts\`).

Cover: 0 XP, exactly on a level boundary, one XP below and above it, a big number, and what a negative number does.

In your note: whether any result surprised you, and whether the function should change.`,
  }),

  // ---------------------------------------------------------------- MGMT3000 Engineering Management
  P({
    key: "pm-pert", unit: "MGMT3000", topic: "pm-plan", kind: "answer", xp: 20, format: "days",
    title: "A PERT estimate",
    prompt: `A task's estimates: optimistic **3** days, most likely **5**, pessimistic **13**. What is its PERT expected time?`,
  }),
  P({
    key: "pm-critical", unit: "MGMT3000", topic: "pm-plan", kind: "answer", xp: 30, format: "days",
    title: "Find the critical path",
    prompt: `| Activity | Days | After |
|---|---|---|
| A | 4 | (start) |
| B | 3 | A |
| C | 6 | A |
| D | 2 | B |
| E | 3 | C and D |

What is the **shortest possible project duration**?`,
  }),
  P({
    key: "pm-float", unit: "MGMT3000", topic: "pm-plan", kind: "answer", xp: 25, format: "days",
    title: "Float",
    prompt: `Using the same table as the critical path problem, how many days of **float** does activity **B** have?`,
  }),
  P({
    key: "pm-build-plan", unit: "MGMT3000", topic: "pm-risk", kind: "build", xp: 60,
    title: "Plan a release like a project manager",
    prompt: `Plan the next real update of your tuition site or Roblox game: a WBS with work packages, a dependency list with durations (PERT where you're unsure), the critical path, a Gantt chart (a spreadsheet is fine) and a risk register with 6 risks and responses.

In your note: the critical path, and the one risk you'd watch most closely.`,
  }),

  // ---------------------------------------------------------------- COMM3003 Business Internship
  P({
    key: "int-build-cv", unit: "COMM3003", topic: "int-find", kind: "build", xp: 50,
    title: "An IT CV with results",
    prompt: `Write a one-to-two page CV: education, your MGI support role, your business, and your projects (tuition platform, Roblox games, and Curtin projects as you finish them). Every point says what you did **and** what came of it. Add your GitHub link and pin your 3 best repositories with clear READMEs.

In your note: the line you rewrote the most, before and after.`,
  }),
  P({
    key: "int-build-star", unit: "COMM3003", topic: "int-find", kind: "build", xp: 40,
    title: "Three STAR stories",
    prompt: `Write three STAR stories (Situation, Task, Action, Result), each under 200 words: a hard technical problem you solved, a time you worked with others (a customer, students, a team), and a mistake you learned from. Say each one out loud with a 2-minute timer.

In your note: which one was hardest to tell well, and why.`,
  }),

  // ---------------------------------------------------------------- Elective (Server Hardening, if chosen)
  P({
    key: "sh-password", unit: "ISEC2002", topic: "sh-network", kind: "answer", xp: 15, format: "the setting's name",
    title: "Turn off SSH passwords",
    prompt: `Which **sshd_config** setting, set to \`no\`, stops SSH logins with a password?`,
  }),
  P({
    key: "sh-root", unit: "ISEC2002", topic: "sh-network", kind: "answer", xp: 15, format: "the setting's name",
    title: "No root over SSH",
    prompt: `Which **sshd_config** setting, set to \`no\`, stops anyone logging in directly as root over SSH?`,
  }),
  P({
    key: "sh-build-harden", unit: "ISEC2002", topic: "sh-basics", kind: "build", xp: 70,
    title: "Harden a test server",
    prompt: `In a **virtual machine** (so a mistake can't lock you out of your real PC), install a server Linux and record \`ss -tulpn\`, the users who can sudo, and pending updates.

Then: update it, set up SSH keys and turn off password and root logins, enable a default-deny firewall that allows only SSH, and install fail2ban. Record \`ss -tulpn\` again and try a password login from another machine.

In your note: what was open before and after, and what the failed password login looked like in the logs.`,
  }),
];

export const PROBLEMS: Problem[] = [...BASE, ...PROBLEMS_W1];

export const problemByKey = (k: string) => PROBLEMS.find((p) => p.key === k);
export const problemsForUnit = (code: string) => PROBLEMS.filter((p) => p.unit === code);
