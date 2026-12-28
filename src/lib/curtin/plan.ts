import type { Session, Week } from "./types";

// The 8-week break plan: about 2 hours a day, 6 days a week (Sunday is rest and never breaks the streak).
// Main block ~1h40 + 20 minutes of maths. Dates come from your plan start (default Mon 28 Dec 2026).
// Keys (w1d1...) and XP must match curtin_plan_sessions in 0051_curtin.sql.

export const XP_MAIN = 40;
export const XP_MATHS = 15;

type Day = { title: string; tasks: string[]; maths: string; problems?: string[]; milestone?: string; unit?: string };
const week = (n: number, theme: string, unit: string, maths: string, goal: string, days: Day[]): Week => ({
  week: n, theme, unit, maths, goal,
  sessions: days.map((d, i): Session => ({ key: `w${n}d${i + 1}`, week: n, day: i + 1, unit: d.unit || unit, title: d.title, tasks: d.tasks, maths: d.maths, problems: d.problems, milestone: d.milestone })),
});

export const WEEKS: Week[] = [
  week(1, "C deep dive: pointers and memory", "COMP2002", "Indices and logarithms",
    "Write C that compiles clean with -Wall -ansi -pedantic and explain every pointer in it.", [
      { title: "Set up and strict C", tasks: ["Read 'Break week 1: day by day' and 'Strict ANSI C' in Unix Systems Programming", "Make a ~/curtin/c folder with a Makefile and hello.c; compile with gcc -Wall -ansi -pedantic", "Do the two C89 problems on paper, then the warning hunt build"], maths: "Read 'Break maths: indices and logs', then the index law and fractional power problems.", problems: ["c1-decl", "c1-intdiv", "c1-build-warn", "m1-index", "m1-frac"] },
      { title: "Pointers and addresses", tasks: ["Read 'Pointers, arrays and sizeof'", "Print addresses of locals with %p and draw the memory on paper", "Answer the two sizeof problems and trace the pointers"], maths: "Logs as the opposite of powers: log2 of 1, 2, 4 ... 1024 from memory, then the log base 2 problem.", problems: ["c-sizeof-ptr", "c-sizeof-arr", "c1-trace", "m1-log2"] },
      { title: "Pointer arithmetic and arrays", tasks: ["Do the two pointer arithmetic problems on paper", "Build the array tools with no square brackets: sum, reverse, find_max", "Test the empty, one-element, even and odd cases"], maths: "Log laws: log(ab), log(a/b), log(a^n), then the two log law problems.", problems: ["c-ptr-arith", "c1-ptr-diff", "c1-build-ptrkit", "m1-loglaw", "m1-logpow"] },
      { title: "Strings by hand", tasks: ["Read 'Strings by hand'", "Do the sizeof vs strlen problem", "Build your own string library without string.h and test it against the real one"], maths: "Change of base: work out log2(100) with ln and check it against powers of 2.", problems: ["c1-strbuf", "c1-build-strings", "m1-cob"] },
      { title: "malloc, free and valgrind", tasks: ["Read 'malloc, free and valgrind'", "Do the leak and use-after-free problems, then run both under valgrind to check", "Start the linked list build (create, push_front, print)"], maths: "Why binary search takes about log2(n) steps, then the binary search problem.", problems: ["c1-leak", "c1-uaf", "c-build-list", "m1-bsearch"] },
      { title: "Week 1 review", tasks: ["From memory, write down 10 things you learned this week, then check your notes", "Sit the 45-minute mini exam (join), notes closed", "Redo any problem you needed hints on, without hints, and push your week's code to GitHub"], maths: "Solve for x, then 5 index and log questions of your own without a calculator.", problems: ["c1-build-join", "m1-solve"] },
    ]),
  week(2, "C deep dive: structs, files and tools", "COMP2002", "Functions and graphs",
    "Build small real programs: structs, files, sorting, a Makefile, and find bugs with gdb.", [
      { title: "Structs and typedef", tasks: ["Read 'Structs and function pointers'", "Make a struct Student with name and mark; pass it by pointer to a print function", "Use -> and . correctly and say when each is used"], maths: "What a function is: domain, range, and plotting y = 2x + 1 and y = x^2 by hand." },
      { title: "Finish the linked list", tasks: ["Finish list.c and its tests", "valgrind --leak-check=full until 0 bytes lost", "Hand in the linked list build"], maths: "Exponential vs linear growth: plot 2^x and 10x for x = 0 to 10.", problems: ["c-build-list"] },
      { title: "Files in C", tasks: ["Read 'Files in C'", "Write a program that copies one text file to another, line by line", "Handle a file that doesn't exist with perror"], maths: "Logarithmic growth: plot log2(x) and compare with x." },
      { title: "Parse, sort, report", tasks: ["Start marks.c: read the CSV into a growing struct array", "Sort with qsort", "Write the report"], maths: "Composite functions: f(g(x)) with 5 examples.", problems: ["c-build-marks"] },
      { title: "Debugging with gdb", tasks: ["Read 'Makefiles, gdb and valgrind'", "Practise break, run, next, step, print, bt, watch on your marks program", "Put in a bug on purpose and find it with gdb only"], maths: "Inverse functions: find the inverse of y = 3x - 2 and y = 2^x." },
      { title: "Makefiles properly", tasks: ["Write a Makefile with separate .o files and a clean target", "Change a header and check only the right files rebuild", "Hand in the Makefile + gdb build"], maths: "Week review: sketch 4 graphs from their equations without a calculator.", problems: ["c-build-make"] },
    ]),
  week(3, "Unix from C: processes, files, pipes, signals", "COMP2002", "Sequences and sigma notation",
    "Use the system calls a shell is made of: fork, exec, wait, open, dup2, pipe and signals.", [
      { title: "Processes and fork", tasks: ["Read 'Processes: fork, exec, wait'", "Print getpid() and getppid() before and after a fork", "Do the fork counting problem"], maths: "Arithmetic sequences: nth term and sum of 1 + 2 + ... + n.", problems: ["os-fork-count"], unit: "COMP2002" },
      { title: "exec and wait", tasks: ["Run ls from your own program with execvp", "Read the child's exit status with WIFEXITED and WEXITSTATUS", "Start the command runner build"], maths: "Sigma notation: write 5 sums with sigma and evaluate them.", problems: ["usp-build-runner"] },
      { title: "File descriptors and dup2", tasks: ["Read 'File descriptors and redirection'", "Write to a file using only open, write and close", "Do the dup2 problem"], maths: "Geometric sequences: 1 + 2 + 4 + ... + 2^n and where it shows up in binary.", problems: ["usp-dup2"] },
      { title: "Pipes", tasks: ["Read 'Pipes'", "Pass a message from parent to child through a pipe", "Do the pipe problem, then start ls | wc -l"], maths: "Sum of a geometric series: the formula and 3 examples.", problems: ["usp-pipe-end", "usp-build-pipe"] },
      { title: "Signals", tasks: ["Read 'Signals'", "Catch SIGINT with sigaction and print a message instead of dying", "Do the signals problem"], maths: "Recursion and sequences: write Fibonacci as a recurrence and work out the first 12 terms.", problems: ["usp-signals"] },
      { title: "Shell project: first two milestones", tasks: ["Turn the command runner into your shell: a prompt, cd and exit as built-ins", "Add fork/exec/wait with exit codes", "Hand in shell milestones 1 and 2 with a commit link"], maths: "Week review: 6 sequence and sigma questions.", milestone: "shell-2" },
    ]),
  week(4, "Operating Systems: processes and scheduling", "COMP2006", "Probability basics",
    "Explain what the kernel does for a process and schedule processes by hand and in code.", [
      { title: "What an OS does", tasks: ["Read 'What an OS does' and 'Processes and the PCB'", "Draw the 5-state process diagram from memory", "Run ps -ef and top, find a process's state"], maths: "Probability: sample spaces, P(A) = favourable / total, 5 dice and card questions." },
      { title: "FCFS and SJF", tasks: ["Read 'CPU scheduling'", "Draw both Gantt charts on paper", "Do the FCFS and SJF problems"], maths: "Complement rule and P(A or B).", problems: ["os-fcfs", "os-sjf"] },
      { title: "Round Robin and priority", tasks: ["Work Round Robin with quantum 4 step by step", "Do the RR problem", "Write down when RR beats FCFS and when it doesn't"], maths: "Independent events: P(A and B) = P(A) x P(B).", problems: ["os-rr"] },
      { title: "Process trees", tasks: ["Do the fork logic problem with a drawn tree", "Write a program that makes exactly 3 children of one parent (not a chain)", "Find zombie processes: what happens if the parent never waits?"], maths: "Conditional probability: P(A | B) with a two-way table.", problems: ["os-fork-logic"] },
      { title: "Build the scheduler simulator", tasks: ["Start sched.c: read the processes file into structs", "Get FCFS working and matching your hand answer", "Add Round Robin"], maths: "Expected value: the mean of a dice roll and of a simple game.", problems: ["os-build-sched"] },
      { title: "Finish the simulator + shell redirection", tasks: ["Finish and hand in the scheduler simulator", "Add < > and >> to your shell", "Hand in shell milestone 3"], maths: "Week review: 6 probability questions.", milestone: "shell-3" },
    ]),
  week(5, "Operating Systems: threads and synchronisation", "COMP2006", "Matrices (MATH1019 refresher)",
    "Write threaded C that is correct every time, and explain why the broken version isn't.", [
      { title: "Threads", tasks: ["Read 'Threads'", "Start 4 threads that each print their number; join them all", "Compile with -pthread and explain what changes"], maths: "Matrix addition and multiplication by hand, 2x2 and 3x3." },
      { title: "Race conditions and mutexes", tasks: ["Read 'Race conditions and mutexes'", "Two threads add 1 to a shared counter a million times each: see the wrong total", "Fix it with a mutex"], maths: "Matrix multiplication isn't commutative: find A x B and B x A." },
      { title: "Producer and consumer", tasks: ["Read 'Condition variables'", "Write the bounded buffer", "Hand in the producer and consumer build"], maths: "Identity and transpose; why (AB)^T = B^T A^T.", problems: ["os-build-prodcons"] },
      { title: "Semaphores", tasks: ["Read 'Semaphores'", "Redo the bounded buffer with POSIX semaphores (sem_init, sem_wait, sem_post)", "Compare the two versions in 5 lines"], maths: "Determinant and inverse of a 2x2 matrix." },
      { title: "Deadlock", tasks: ["Read 'Deadlock'", "Make two threads deadlock on purpose with two mutexes", "Fix it by locking in one fixed order"], maths: "Solve a 2x2 system of equations with the inverse matrix." },
      { title: "Shell pipes", tasks: ["Add one pipe (a | b) to your shell, then any number", "Check with valgrind and close every pipe end", "Hand in shell milestone 4"], maths: "Week review: matrices as data (a table of marks as a matrix, sums of rows).", milestone: "shell-4" },
    ]),
  week(6, "Operating Systems: memory and files", "COMP2006", "Vectors and the dot product",
    "Translate addresses, simulate page replacement and explain how files are stored.", [
      { title: "Paging", tasks: ["Read 'Memory and paging'", "Split 3 addresses into page number and offset (4 KB pages)", "Do the page table size problem"], maths: "Vectors: add, subtract and scale 2D and 3D vectors.", problems: ["os-page-table"] },
      { title: "TLB and multilevel tables", tasks: ["Read the TLB part again and work out an effective access time example", "Explain in 5 lines why 2-level page tables save memory", "Check getconf PAGESIZE on your machine"], maths: "Length of a vector and unit vectors." },
      { title: "Page replacement", tasks: ["Read 'Page replacement'", "Do FIFO and LRU by hand in a table", "Do both problems"], maths: "Dot product: formula and the angle between two vectors.", problems: ["os-fifo", "os-lru"] },
      { title: "File systems", tasks: ["Read 'File systems and inodes'", "Run ls -li and stat; make a hard link and a symlink and compare inode numbers", "Delete the original: which link still works, and why?"], maths: "Dot product as similarity (this is what machine learning uses): compare 3 short vectors." },
      { title: "Shell signals and background jobs", tasks: ["Make Ctrl-C stop the running command, not your shell", "Add & to run a command in the background and reap it", "Hand in shell milestone 5"], maths: "Projection of one vector on another.", milestone: "shell-5" },
      { title: "OS review", tasks: ["Write a one-page OS summary from memory, then check it", "Redo the problems you used hints on", "List 5 questions to ask in your first OS lecture"], maths: "Week review: 6 vector questions." },
    ]),
  week(7, "Networking basics: layers, signals, addresses", "CMPE2000", "Derivatives: the idea",
    "Explain the layers, compute channel limits and subnet by hand without a calculator.", [
      { title: "Layers and encapsulation", tasks: ["Read 'Layers: OSI and TCP/IP'", "Draw a packet with every header for a web request", "Do the router layer problem"], maths: "Gradient of a straight line and the gradient at a point on a curve (by drawing tangents).", problems: ["net-router-layer"] },
      { title: "Signals and channel limits", tasks: ["Read 'The physical layer'", "Do the Nyquist and Shannon problems", "Explain bandwidth vs bit rate to an imaginary student"], maths: "The derivative of x^n.", problems: ["net-nyquist", "net-shannon"] },
      { title: "Data link: framing, errors, Ethernet", tasks: ["Read 'Data link layer'", "Find your MAC address with ip link", "Do the parity problem; work one CRC by hand"], maths: "Derivatives of sums and constants: 6 questions.", problems: ["net-parity"] },
      { title: "IPv4 addressing", tasks: ["Read 'IPv4 and subnetting'", "Convert 5 addresses to binary", "Do the hosts and network address problems"], maths: "Where a function is increasing or decreasing from its derivative.", problems: ["net-hosts", "net-netaddr"] },
      { title: "Subnetting practice + home network map", tasks: ["Do the broadcast problem, then 5 more subnetting questions of your own", "Map your home network: router, PCs, phones, their IPs", "Hand in home lab milestone 1"], maths: "Maximum and minimum points: set the derivative to 0.", problems: ["net-bcast"], milestone: "lab-1" },
      { title: "Networking review", tasks: ["Subnet a /24 into 4 equal subnets and list every range", "Explain to yourself what happens when you type a URL (up to the IP packet)", "Redo the problems you used hints on"], maths: "Week review: why gradient descent goes downhill (the idea only)." },
    ]),
  week(8, "Networking: transport, apps, management + Cloud prep", "CMPE2000", "Statistics: mean, variance, the normal curve",
    "Read real traffic in Wireshark, then get a head start on Cloud Computing, your fourth S1 unit.", [
      { title: "TCP and UDP", tasks: ["Read 'Transport: TCP and UDP'", "Run ss -tun and find a TCP and a UDP connection", "Do the handshake problem"], maths: "Mean, median and mode of a data set.", problems: ["net-handshake"] },
      { title: "DNS and HTTP in Wireshark", tasks: ["Read 'Applications: DNS and HTTP'", "Capture a web visit", "Hand in the capture build"], maths: "Variance and standard deviation by hand.", problems: ["net-build-capture"] },
      { title: "Routing, ping and traceroute", tasks: ["Read 'Routing and ICMP'", "traceroute to google.com and read each hop", "Check your routing table with ip route"], maths: "The normal distribution and the 68-95-99.7 rule." },
      { title: "Network management + home lab captures", tasks: ["Read 'Network management'", "Capture ARP, DNS and the TCP handshake on your home network and label them", "Hand in home lab milestone 2"], maths: "z-scores: how unusual is a mark of 85 if the mean is 70 and the SD is 10?", milestone: "lab-2" },
      { title: "Cloud prep: service models", tasks: ["Read 'Service and deployment models' in Cloud Computing", "Do the service model problem", "Write down which parts of your Bloxy site are IaaS, PaaS and SaaS (Vercel, Supabase, GitHub)"], maths: "Correlation: what r = 0.9 and r = -0.2 mean.", problems: ["cl-model"], unit: "CNCO3003" },
      { title: "Cloud prep: containers + plan semester 1", tasks: ["Read 'Containers in practice' and 'Scaling, availability and cost'", "Do the availability problem, then start the Docker build if you have time", "Check your four S1 units in the course map and plan your first two weeks"], maths: "Break review: 10 mixed maths questions from all 8 weeks.", problems: ["cl-nines", "cl-build-docker"], unit: "CNCO3003" },
    ]),
];

export const ALL_SESSIONS: Session[] = WEEKS.flatMap((w) => w.sessions);
export const sessionByKey = (k: string) => ALL_SESSIONS.find((s) => s.key === k);

/** the date of a session from the plan start (YYYY-MM-DD), matching curtin_session_date() in SQL */
export function sessionDate(planStart: string, s: { week: number; day: number }) {
  const d = new Date(planStart + "T00:00:00Z");
  d.setUTCDate(d.getUTCDate() + (s.week - 1) * 7 + (s.day - 1));
  return d.toISOString().slice(0, 10);
}

export function niceDate(iso: string) {
  return new Date(iso + "T00:00:00Z").toLocaleDateString("en-GB", { weekday: "short", day: "numeric", month: "short", timeZone: "UTC" });
}
