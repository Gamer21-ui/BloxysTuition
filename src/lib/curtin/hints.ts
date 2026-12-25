import "server-only";
import { HINTS_W1 } from "./hints-week1";

// Hints for the practice problems. Server only: a hint reaches the browser only after the database has recorded
// that it was opened (curtin_reveal_hint), so the "no hints" bonus can't be faked by reading the page's code.
// Each list goes from a nudge to nearly there, never the answer itself.

const BASE: Record<string, string[]> = {
  "os-fcfs": [
    "Waiting time = the time a process starts running minus the time it arrived (with no preemption, it runs once).",
    "FCFS runs them in arrival order with no gaps here: P1 starts at 0, so P2 starts when P1 finishes, at 8.",
    "Work out each start time (0, 8, then 12, then...), subtract each arrival time, add the four waits and divide by 4.",
  ],
  "os-sjf": [
    "Non-preemptive: once a process starts, it runs to the end. Only pick among processes that have already arrived.",
    "At time 0 only P1 is there, so P1 runs 0 to 8. At time 8, P2, P3 and P4 are all waiting.",
    "At 8, pick the shortest burst of the three, then the next shortest. Waiting = start minus arrival.",
  ],
  "os-rr": [
    "Keep a written ready queue and update it at every quantum boundary. Track each process's remaining burst.",
    "P1 runs 0 to 4 (4 left). By then P2, P3 and P4 have arrived, so the queue becomes P2, P3, P4, P1.",
    "Find each process's completion time, then waiting = completion - arrival - burst. Check: P2 finishes at 8.",
  ],
  "os-fork-count": [
    "Each fork() doubles the number of processes running the rest of the code.",
    "After the first fork there are 2 processes, and both of them run the second fork.",
    "Count processes after three doublings; each of them reaches the printf once.",
  ],
  "os-fork-logic": [
    "Draw a tree. In the parent fork() returns a positive pid (true); in the child it returns 0 (false).",
    "The first child sees 0 && ..., so it skips the second fork and the body. The parent goes on to the second fork().",
    "The second child also gets false. Only the original parent gets true && true and runs the body's fork(). Count every process at the printf.",
  ],
  "os-fifo": [
    "Write the 3 frames as columns and go through the string one page at a time, marking F for a fault.",
    "FIFO throws out the page that was loaded longest ago, even if it was just used. A hit doesn't change the order.",
    "After 7, 0, 1 load (3 faults), page 2 replaces 7. Keep going: the next hit is the 0 right after.",
  ],
  "os-lru": [
    "Same table as FIFO, but on a hit the page becomes the most recently used.",
    "When a fault needs a victim, look backwards in the string: the page used longest ago leaves.",
    "LRU should give fewer faults than FIFO on this string. The first 4 faults are the same as FIFO.",
  ],
  "os-page-table": [
    "A 4 KB page needs enough offset bits to number every byte in it: 4096 = 2^?.",
    "Offset bits = 12, so the page number is what's left of the 32 bits.",
    "One entry per possible page number: 2 to the power of (32 - 12).",
  ],
  "os-build-sched": [
    "Start with a struct per process: name, arrival, burst, remaining, start, finish. Read lines with fgets + sscanf.",
    "For RR, a simple circular queue of indices (an int array with head and tail) is enough. Add new arrivals before re-adding the preempted one.",
    "Print the Gantt chart by recording (process, from, to) slices as you simulate, then print them at the end.",
  ],
  "os-build-prodcons": [
    "The buffer needs: an int array, a count, an in index and an out index, all touched only while holding the mutex.",
    "Producer: lock, while (count == SIZE) wait on not_full, put, signal not_empty, unlock. The consumer is the mirror.",
    "To stop the consumers, they need to know how many items in total will come (40). Count items taken under the mutex.",
  ],
  "c-sizeof-ptr": [
    "sizeof looks at the type of the expression, not at what it points to.",
    "s has type char *. What is the size of any pointer on a 64-bit machine?",
    "64 bits is how many bytes?",
  ],
  "c-sizeof-arr": [
    "Here t is an array, not a pointer, so sizeof gives the size of the whole array.",
    "The array is sized to fit the string literal, including something invisible at the end.",
    "Count the letters of hello, then add one for the terminating '\\0'.",
  ],
  "c-ptr-arith": [
    "a + 1 points at a[1], so p[0] is 20.",
    "*(p + 2) is the same as p[2], which is a[3].",
    "p[-1] is a[0]. Add the two values.",
  ],
  "c-build-list": [
    "Use a node struct { char *data; struct Node *next; } and a list struct with head (and tail, for push_back).",
    "Copy strings with malloc(strlen(s) + 1) and strcpy. In ANSI C, strdup isn't standard, so write your own.",
    "For remove, keep a pointer to the previous node (or use a pointer-to-pointer trick). Free the string before the node.",
  ],
  "c-build-marks": [
    "Read with fgets into a char buffer, then sscanf(line, \"%49[^,],%19[^,],%d\", ...) and check it returned 3.",
    "Grow the array: when count == capacity, capacity *= 2 and realloc into a temporary pointer first, so a failure doesn't lose the old block.",
    "qsort's compare gets two const void *; cast them to your struct pointer type and return b's mark minus a's mark for highest first.",
  ],
  "c-build-make": [
    "A rule looks like: list.o: list.c list.h (newline, then a TAB) $(CC) $(CFLAGS) -c list.c",
    "Compile with -g so gdb can show line numbers. Start with: gdb ./prog, then break the function with the loop.",
    "watch i (or watch arr[i]) stops every time it changes. print shows values; bt shows how you got there.",
  ],
  "usp-dup2": [
    "dup2(fd, 1) makes file descriptor 1 (stdout) point at out.txt. Closing fd afterwards doesn't close 1.",
    "stderr is descriptor 2, which was never changed.",
    "printf's output is buffered, but the buffer is flushed when the program exits normally. Which letter goes through descriptor 1?",
  ],
  "usp-pipe-end": [
    "Think of it like standard input and output: stdin is 0, stdout is 1.",
    "You read from the end that matches stdin.",
    "man 2 pipe says it in the first paragraph.",
  ],
  "usp-signals": [
    "They exist so the system (or you) can always stop a process, whatever it does.",
    "One ends the process for good; the other pauses it.",
    "Their numbers are 9 and 19 on Linux. Check kill -l.",
  ],
  "usp-build-runner": [
    "Pattern: pid = fork(); if (pid == 0) { execvp(argv[0], argv); perror(argv[0]); exit(127); } else waitpid(pid, &status, 0);",
    "argv must end with a NULL pointer. Grow it with realloc as you strtok each word.",
    "fgets keeps the newline: replace it with '\\0' before splitting (or add \\n to strtok's delimiters).",
  ],
  "usp-build-pipe": [
    "pipe(fds) first, then fork twice. Child 1: dup2(fds[1], 1). Child 2: dup2(fds[0], 0).",
    "Every process must close the pipe ends it doesn't use, including the originals after dup2.",
    "wc stops reading only when it sees end of file, which happens when every write end is closed.",
  ],
  "net-hosts": [
    "/26 means 26 bits are the network part. How many bits are left for hosts?",
    "Host bits = 32 - 26 = 6, so 2^6 addresses in the subnet.",
    "Two addresses can't go to hosts: the network address and the broadcast address.",
  ],
  "net-netaddr": [
    "A /27 subnet has 2^5 = 32 addresses, so subnets start at multiples of 32 in the last byte.",
    "List them: 0, 32, 64, 96... Which block does 77 fall in?",
    "The network address is the first address of that block (the first three bytes stay the same).",
  ],
  "net-bcast": [
    "A /25 splits the last byte into two blocks of 128: 0 to 127 and 128 to 255.",
    "130 is in the second block.",
    "The broadcast address is the last address of the block.",
  ],
  "net-nyquist": [
    "Nyquist for a noiseless channel: max bit rate = 2 x B x log2(L).",
    "B = 3000 Hz and L = 4 levels.",
    "log2(4) = 2. Multiply it out.",
  ],
  "net-shannon": [
    "Shannon: C = B x log2(1 + S/N), where S/N is a plain ratio, not decibels.",
    "dB = 10 x log10(S/N), so 30 dB means S/N = 10^3.",
    "log2(1001) is just under 10 (2^10 = 1024). Use a calculator: log2(x) = ln(x) / ln(2).",
  ],
  "net-router-layer": [
    "Routers forward packets using IP addresses.",
    "The OSI layers from the bottom: physical, data link, network, transport...",
    "IP belongs to the network layer. What number is that?",
  ],
  "net-parity": [
    "Even parity: the total number of 1s, including the parity bit, must be even.",
    "Count the 1s in 1011001.",
    "If the count is already even, the parity bit doesn't need to add another 1.",
  ],
  "net-handshake": [
    "The client starts by asking to synchronise sequence numbers.",
    "The server answers with its own synchronise and an acknowledgement of the client's.",
    "The client finishes by acknowledging the server's. Use the flag names from a TCP header.",
  ],
  "net-build-capture": [
    "Filters help: dns, tcp.flags.syn == 1, arp, http. Clear the ARP cache with: sudo ip neigh flush all",
    "Pick a site that still answers on plain http if you want to read the HTTP request; otherwise you'll see a TLS Client Hello.",
    "Click a packet and expand each layer in the middle pane: Frame, Ethernet II, Internet Protocol, TCP, then the data.",
  ],
  "hci-fitts": [
    "Shannon form: ID = log2(D / W + 1), D = distance, W = width.",
    "D / W = 300 / 20 = 15.",
    "log2(16) is a whole number.",
  ],
  "hci-sus": [
    "Odd questions (1, 3, 5, 7, 9): score - 1. Even questions (2, 4, 6, 8, 10): 5 - score.",
    "Each odd answer here is 4, so each gives 3. Each even answer is 2, so each gives 3 too.",
    "Add the ten contributions, then multiply by 2.5.",
  ],
  "hci-contrast": [
    "WCAG has two levels people talk about: AA (the usual target) and AAA (stricter).",
    "Large text gets an easier ratio (3:1 at AA). Normal text needs more.",
    "AAA for normal text is 7:1. AA is in between 3 and 7.",
  ],
  "hci-build-heuristic": [
    "The 10 heuristics: visibility of status, match with the real world, user control, consistency, error prevention, recognition over recall, flexibility, minimalist design, error recovery, help.",
    "Severity: 0 not a problem, 1 cosmetic, 2 minor, 3 major, 4 catastrophe. Rate how often it happens and how bad it is.",
    "Use a table: page | problem | heuristic | severity | fix. Screenshots on the phone make the report much stronger.",
  ],
  // ---------------------------------------------------------------- Year 2 Semester 2
  "cs-hex": [
    "Each hex digit is worth 16 times the one to its right.",
    "0x2F = 2 x 16 + F.",
    "F is 15.",
  ],
  "cs-twos": [
    "Start with +5 in 8 bits.",
    "5 = 0000 0101. Now flip every bit.",
    "After flipping, add 1.",
  ],
  "cs-float": [
    "Write 5.75 in binary: 5 is 101, and .75 is .11 (1/2 + 1/4).",
    "Normalise 101.11 to 1.0111 x 2^2. The stored exponent is 2 + 127.",
    "Sign 0, exponent 129 in 8 bits, then the fraction bits after the 1. (0111 then zeros). Group all 32 bits in fours for hex.",
  ],
  "cs-cache": [
    "Split the address into tag, index and offset.",
    "Offset bits = log2(32). Number of lines = 64 KB / 32 B.",
    "Index bits = log2(number of lines). Tag = 32 - index - offset.",
  ],
  "cs-amat": [
    "AMAT = hit time + miss rate x miss penalty.",
    "The miss rate as a decimal is 0.04.",
    "1 + 0.04 x 120.",
  ],
  "cs-amdahl": [
    "Speedup = 1 / ((1 - P) + P / N).",
    "P = 0.75, so the serial part is 0.25.",
    "P / N = 0.75 / 8. Add the serial part, then take 1 over the total.",
  ],
  "cs-build-bits": [
    "Print bits with a loop from 31 down to 0 and (unsigned) x >> i & 1. Shift an unsigned value, not a negative int.",
    "Counting set bits: while (u) { count += u & 1; u >>= 1; } on an unsigned copy, or the x & (x - 1) trick.",
    "x + 1 overflows exactly when x == INT_MAX (from limits.h). Check that first.",
  ],
  "cs-build-asm": [
    "gcc -O0 -S fact.c writes fact.s. Add -fno-asynchronous-unwind-tables to hide the .cfi lines and make it easier to read.",
    "At -O0 look for push %rbp / mov %rsp,%rbp at the start and leave / ret at the end: that's the frame.",
    "At -O1 the compiler may turn the recursion into a loop, or keep values in registers instead of the stack.",
  ],
  "db-cross": [
    "A cross join pairs every row of A with every row of B.",
    "Each of A's rows appears once for each row of B.",
    "Multiply the row counts.",
  ],
  "db-leftjoin": [
    "Each enrolment matches exactly one unit, so those give one row each.",
    "A LEFT JOIN also keeps units with no match, with NULLs on the right.",
    "6 units, 4 have enrolments. Add the matched rows and the unmatched units.",
  ],
  "db-avg-null": [
    "avg skips NULLs: it doesn't treat them as 0.",
    "So only 3 values count.",
    "(80 + 65 + 90) / 3.",
  ],
  "db-nf": [
    "It has one value per cell, so 1NF is fine.",
    "2NF is about columns that depend on only part of a composite key.",
    "Does student_name need unit_code to be known?",
  ],
  "db-acid": [
    "Each purchase on its own was fine. The problem is the two running at once.",
    "The property that stops transactions seeing each other's half-finished work.",
    "A, C, I or D?",
  ],
  "db-build-sql": [
    "Make the keys first: students(id), units(code), enrolments(student_id, unit_code) with both as foreign keys and as the primary key together.",
    "For rank per unit: rank() OVER (PARTITION BY unit_code ORDER BY mark DESC).",
    "Check every query's answer by hand on your small data before trusting it.",
  ],
  "db-build-index": [
    "insert into t(user_id, score) select (random() * 5000)::int, random() * 100 from generate_series(1, 200000);",
    "EXPLAIN ANALYZE select * from t where user_id = 42; then create index on t(user_id); then the same EXPLAIN ANALYZE.",
    "An index on user_id doesn't help a query that filters on something else, or one that needs most of the table.",
  ],
  "ct-cgroups": [
    "Namespaces control what a container can see. This is the other feature.",
    "It groups processes and controls the resources the group gets.",
    "Its name is short for control groups.",
  ],
  "ct-build-container": [
    "podman ps on the host shows the running container; podman top <name> or ps -ef --forest shows its process.",
    "ls -l /proc/self/ns shows a number for each namespace. Different numbers inside and outside mean different namespaces.",
    "With --memory, a process that goes over the limit is killed by the kernel's OOM killer (check the exit code: 137 = 128 + SIGKILL).",
  ],
  "ct-build-bench": [
    "A 4000 x 4000 int array is 64 MB: make it static or malloc it, not a local (the stack is only about 8 MB).",
    "Row order: for i, for j, a[i][j]. Column order: for j, for i, a[i][j].",
    "Print the sum too, or -O2 may delete the loop because its result is never used.",
  ],
  "nd-vlsm": [
    "A subnet needs hosts + 2 addresses (network and broadcast).",
    "52 addresses fit in the next power of two up.",
    "64 addresses = 2^6 host bits, so the prefix is 32 - 6.",
  ],
  "nd-summary": [
    "Write the third byte of each network in binary: 4, 5, 6 and 7.",
    "4 = 000001 00 and 7 = 000001 11. The first 6 bits of the third byte are the same.",
    "16 bits (first two bytes) + 6 bits = the prefix length. The network is the lowest of the four.",
  ],
  "nd-series": [
    "In series, every device must work: multiply the availabilities.",
    "0.995 x 0.995.",
    "Turn the decimal into a percentage.",
  ],
  "nd-parallel": [
    "In parallel, the site is down only if all three are down at once.",
    "Each is down 5% of the time: 0.05. All three: 0.05 cubed.",
    "Availability = 1 - (0.05 x 0.05 x 0.05), as a percentage.",
  ],
  "nd-acl": [
    "ACL lines are checked in order, first match wins.",
    "SSH is TCP port 22, so the only line doesn't match.",
    "Every ACL ends with an invisible line. What does it do?",
  ],
  "nd-build-plan": [
    "Hosts + 2, rounded up to a power of two: 400 needs 512 (/23), 120 needs 128 (/25), and so on.",
    "Start at 172.20.0.0 with the biggest block and allocate each next block right after the previous one.",
    "A /22 has 1024 addresses. Add up what you used to find what's left.",
  ],
  // ---------------------------------------------------------------- Year 3
  "cl-model": [
    "You manage your code and data. Who manages the servers and the operating system?",
    "IaaS gives you a machine to manage; SaaS gives you finished software.",
    "The one in the middle: you bring the app, they run the platform.",
  ],
  "cl-nines": [
    "Downtime fraction = 100% - 99.95% = 0.05% = 0.0005.",
    "A year has 365 x 24 hours.",
    "0.0005 x 8760.",
  ],
  "cl-build-docker": [
    "Stage 1: FROM alpine AS build, RUN apk add --no-cache build-base, COPY, RUN gcc ...",
    "Stage 2: FROM alpine, COPY --from=build /app/prog /prog, CMD [\"/prog\"].",
    "Compile with -static in stage 1 if you want the final stage to be FROM scratch (even smaller).",
  ],
  "ds-lamport": [
    "On receiving: C = max(local, message) + 1.",
    "max(5, 9) + 1 gives the clock after the receive event.",
    "A local event adds 1 more.",
  ],
  "ds-quorum": [
    "Reads are guaranteed to see the latest write when R + W > N.",
    "N = 7 and W = 4, so R + 4 must be more than 7.",
    "The smallest whole number that works.",
  ],
  "ds-raft": [
    "Raft commits an entry when a majority of servers have it.",
    "A majority of 9 is 5.",
    "How many can be missing while 5 are still up?",
  ],
  "ds-build-echo": [
    "After accept, fork: the child closes the listening socket and serves the client; the parent closes the client socket and loops.",
    "Reap children with a SIGCHLD handler that calls waitpid(-1, NULL, WNOHANG) in a loop, or ignore SIGCHLD with SA_NOCLDWAIT.",
    "read returning 0 means the client closed the connection: close your end and exit the child.",
  ],
  "cap-risk": [
    "Risk score = likelihood x impact.",
    "Both are on a 1 to 5 scale.",
    "3 x 4.",
  ],
  "cap-build-stories": [
    "Start each story with As a (who): student, tutor, parent. Each wants something different.",
    "Acceptance criteria: Given (the situation), When (they do something), Then (what they see). Make each testable.",
    "If a story is 8 points or more, split it by step, by type of user, or by happy path vs errors.",
  ],
  "ml-mse": [
    "Errors: true minus predicted, for each of the four.",
    "Errors are -1, 0, 2 and 0. Square each.",
    "Add the squares and divide by 4.",
  ],
  "ml-step": [
    "Prediction first: y-hat = 2 x 3 + 0.",
    "dLoss/dw = 2 x (y-hat - y) x x = 2 x (6 - 12) x 3.",
    "w_new = w - learning rate x dLoss/dw. Subtracting a negative moves w up.",
  ],
  "ml-sigmoid": [
    "e^0 is 1.",
    "So the bottom is 1 + 1.",
    "1 over that.",
  ],
  "ml-precision": [
    "Precision asks: of everyone the model flagged, how many really were at risk?",
    "Flagged = TP + FP.",
    "30 / (30 + 10).",
  ],
  "ml-recall": [
    "Recall asks: of everyone really at risk, how many did the model catch?",
    "Really at risk = TP + FN.",
    "30 / (30 + 20).",
  ],
  "ml-build-linreg": [
    "Standardise x first (subtract the mean, divide by the standard deviation), or gradient descent will be slow or unstable.",
    "Vectorised gradients: err = w * x + b - y; dw = 2 * mean(err * x); db = 2 * mean(err).",
    "If the loss goes up or becomes nan, the learning rate is too big.",
  ],
  "cap-boundary": [
    "There are two boundaries: 0 and 100.",
    "At each boundary test just below, on, and just above it.",
    "Three values per boundary.",
  ],
  "cap-build-tests": [
    "xpForLevel(L) = 40 x L x (L - 1), so level 2 starts at 80 XP and level 3 at 240.",
    "Test 79, 80, 81 for the level 2 boundary.",
    "Run it with: npx esbuild yourtest.ts --bundle --platform=node --outfile=/tmp/t.js && node /tmp/t.js",
  ],
  "pm-pert": [
    "E = (O + 4M + P) / 6.",
    "O = 3, M = 5, P = 13.",
    "(3 + 20 + 13) / 6.",
  ],
  "pm-critical": [
    "List every path from start to finish: A-B-D-E and A-C-E.",
    "Add up each path's days.",
    "The longest path is the critical path, and its length is the shortest project duration.",
  ],
  "pm-float": [
    "Float = how much an activity can slip without delaying the project.",
    "B sits on path A-B-D-E. Compare its length with the critical path's.",
    "The difference between the two paths is B's float.",
  ],
  "pm-build-plan": [
    "WBS levels: phases (design, build, test, release), then work packages of 1 to 10 days.",
    "Write dependencies as a table (activity, days, after) first, then find every path.",
    "Risks: think people, technology, time, money and outside events (like a Roblox update breaking your game).",
  ],
  "int-build-cv": [
    "Action verb + what + result: Built, Secured, Reduced, Led, Supported...",
    "Numbers make results real: how many students, how many tests, how fast.",
    "A README should say what the project is, a screenshot, how to run it, and what you learned.",
  ],
  "int-build-star": [
    "Situation and Task in two sentences; most of the words go on Action.",
    "Say I, not we, for what you did yourself.",
    "End with a Result and what you'd do differently.",
  ],
  "sh-password": [
    "The setting is about how users authenticate.",
    "Its value can be yes or no, and it's about passwords.",
    "Two words joined together: Password + Authentication.",
  ],
  "sh-root": [
    "The setting decides whether a certain user may log in.",
    "It starts with Permit.",
    "Permit + the admin user's name + Login.",
  ],
  "sh-build-harden": [
    "Use VirtualBox, GNOME Boxes or virt-manager with Ubuntu Server or Debian; give it a host-only or bridged network so you can SSH in.",
    "Keep one SSH session open while you change sshd_config and test with a second one.",
    "sudo journalctl -u ssh (or sshd) shows the refused password attempts; sudo fail2ban-client status sshd shows bans.",
  ],
};

export const HINTS: Record<string, string[]> = { ...BASE, ...HINTS_W1 };

/** hints 1..n for a problem (n already checked by the database) */
export const hintsUpTo = (key: string, n: number) => (HINTS[key] || []).slice(0, Math.max(0, n));
