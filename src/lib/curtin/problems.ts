import type { Problem } from "./types";

// Practice problems. Answer problems are checked by the database (curtin_check_answer); build problems are
// programs you write and hand in with a note. Hints are in hints.ts (server only), opened one at a time.
// XP and hint counts must match curtin_problems in 0051_curtin.sql (scripts/dev/curtin-check.ts checks this).

const P = (p: Omit<Problem, "hints"> & { hints?: number }): Problem => ({ hints: 3, ...p });

export const PROBLEMS: Problem[] = [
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
];

export const problemByKey = (k: string) => PROBLEMS.find((p) => p.key === k);
export const problemsForUnit = (code: string) => PROBLEMS.filter((p) => p.unit === code);
