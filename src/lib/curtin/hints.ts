import "server-only";

// Hints for the practice problems. Server only: a hint reaches the browser only after the database has recorded
// that it was opened (curtin_reveal_hint), so the "no hints" bonus can't be faked by reading the page's code.
// Each list goes from a nudge to nearly there, never the answer itself.

export const HINTS: Record<string, string[]> = {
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
};

/** hints 1..n for a problem (n already checked by the database) */
export const hintsUpTo = (key: string, n: number) => (HINTS[key] || []).slice(0, Math.max(0, n));
