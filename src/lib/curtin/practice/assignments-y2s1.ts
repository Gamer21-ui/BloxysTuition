import type { Assignment } from "./types";

// Mock assignments for Year 2 Semester 1, written the way a Curtin assignment reads: a scenario, a spec, what to hand
// in, the rules and a marking rubric. They're practice, not the real ones: real specs will differ, but the skills match.

const C_RULES = [
  "Language: ANSI C. Must compile with gcc -Wall -ansi -pedantic (add -pthread where threads are used) with zero warnings.",
  "A Makefile with separate .o files and a clean target. make with no arguments builds everything.",
  "valgrind --leak-check=full reports 0 bytes lost and 0 errors on your test runs.",
  "Comment every function: what it does, its parameters, what it returns, and who frees what.",
  "No global variables except where the spec allows (signal flags, shared thread data).",
  "Put it in a private GitHub repo with small, meaningful commits; your link goes in the submission.",
];

export const ASSIGNMENTS_Y2S1: Assignment[] = [
  // ---------------------------------------------------------------- COMP2006 Operating Systems
  {
    key: "os-a1", unit: "COMP2006", title: "Multi-threaded CPU scheduler simulator", hours: 20, minHours: 8, xp: 300,
    brief: `## Scenario

A small cloud company wants to compare scheduling policies before choosing one for its job queue. You'll write a
simulator where **threads play the parts of an OS**: one thread reads incoming jobs, and several CPU threads schedule
them, all sharing a ready queue safely.

## Specification

1. \`schedsim jobs.txt POLICY [QUANTUM]\` where POLICY is \`FCFS\`, \`SJF\` (non-preemptive) or \`RR\`.
2. \`jobs.txt\` has one job per line: \`id arrival burst\` (integers). Reject malformed lines with a clear message
   and line number; don't crash.
3. A **loader thread** adds each job to a bounded ready queue (capacity 10) when the simulated clock reaches its
   arrival time. If the queue is full, it waits (condition variable, no busy waiting).
4. **Two CPU threads** take jobs from the queue according to the policy. For RR, an unfinished job goes back to the
   end of the queue after its quantum.
5. Simulated time, not real time: keep a shared clock that advances in whole units. You decide how the threads agree
   on time; explain it in the report. (Hint: a barrier or a "tick" condition variable.)
6. Output a log line for every event (\`t=5 CPU1 starts J3\`, \`t=9 J3 done\`) to \`simulation.log\`, then each job's
   waiting and turnaround time and the averages.
7. All shared data is protected by mutexes; there are no races (run it 50 times: results must be identical).

## Report (max 4 pages)

- How the threads synchronise (a diagram helps), and why it can't deadlock.
- Results for the three policies on the provided-style test file (make a 12-job file with a mix of short and long jobs).
- Which policy you'd recommend for the company's mostly short jobs, with numbers.
- Two bugs you hit and how you found them.`,
    deliverables: ["Source code, headers and Makefile", "Your test job files and expected outputs worked out by hand for at least one small file", "simulation.log from each policy", "The report (PDF)"],
    rules: C_RULES,
    rubric: [
      { name: "Correct scheduling for FCFS, SJF and RR", weight: 30, top: "All three match hand-worked answers on at least two files, including ties and idle CPU time." },
      { name: "Thread synchronisation", weight: 25, top: "Mutex and condition variables used correctly, no busy waiting, identical results across 50 runs, shutdown is clean." },
      { name: "Robustness and memory", weight: 15, top: "Bad input handled with useful messages; valgrind clean; no fixed limits on job count." },
      { name: "Code quality", weight: 10, top: "Small functions, clear names, comments on every function, sensible files and Makefile." },
      { name: "Report", weight: 20, top: "Clear sync explanation with a diagram, results table, a justified recommendation, honest bug notes." },
    ],
  },
  {
    key: "os-a2", unit: "COMP2006", title: "Page replacement simulator and analysis", hours: 14, minHours: 6, xp: 250,
    brief: `## Scenario

An embedded systems team must pick a page replacement policy for a device with very little RAM. They've given you
memory reference traces and want evidence, not opinions.

## Specification

1. \`pagesim trace.txt FRAMES POLICY\` with POLICY one of \`FIFO\`, \`LRU\`, \`CLOCK\`, \`OPT\`.
2. A trace file is a list of page numbers (whitespace separated, any length). Generate three of your own with a
   small generator program: **uniform random**, **looping** (e.g. pages 0-9 over and over) and **local** (most
   references near the last one, with occasional jumps).
3. Output the number of page faults and the fault rate; with \`-v\`, print the frames after every reference
   (the same table you'd draw by hand).
4. A \`--sweep\` option runs frames 1 to 20 for a policy and prints a CSV of frames vs faults.
5. OPT needs the future: look ahead in the trace efficiently enough that a 100 000-reference trace finishes in
   seconds, not minutes (explain your approach).

## Report (max 4 pages)

- A graph of faults vs frames for all four policies on each trace (from your CSVs).
- Did you find **Belady's anomaly** with FIFO? Show the trace and frame counts, or explain why it didn't appear.
- Why LRU behaves badly on the looping trace when frames are fewer than the loop size.
- Your recommendation for the device, and what it would cost to implement in hardware or the kernel.`,
    deliverables: ["Source code and Makefile", "The trace generator and the three traces", "CSV files and graphs", "The report (PDF)"],
    rules: C_RULES,
    rubric: [
      { name: "Correct policies", weight: 35, top: "All four match hand-worked results on the 13-reference string from the notes and on your own small cases." },
      { name: "Performance and design", weight: 15, top: "OPT and LRU run fast on 100k references; the data structures are explained and sensible." },
      { name: "Experiments", weight: 20, top: "Three well-designed traces, full sweeps, clear graphs with labelled axes." },
      { name: "Analysis", weight: 20, top: "Belady's anomaly and the looping case explained with evidence; a recommendation that follows from the data." },
      { name: "Code quality and memory", weight: 10, top: "valgrind clean, clear structure, every function commented." },
    ],
  },
  {
    key: "os-a3", unit: "COMP2006", title: "Banker's algorithm with real threads", hours: 12, minHours: 5, xp: 220,
    brief: `## Scenario

A lab booking system hands out shared equipment (3 kinds: oscilloscopes, Raspberry Pis, soldering stations). Students'
programs run as threads that request and release equipment. The system must never deadlock.

## Specification

1. Read a file with: the number of each resource, then for each of N threads its **max** need.
2. Implement the **safety algorithm** and the **resource-request algorithm** (grant only if the state stays safe;
   otherwise the thread waits on a condition variable until releases make it safe).
3. Start N threads. Each loops 5 times: request a random amount up to its remaining need, "use" it
   (sleep briefly), release a random part. At the end it releases everything.
4. Print every decision: \`T2 requests (1,0,2): granted, safe sequence T1 T2 T0 T3\` or \`... denied (unsafe), waiting\`.
5. Add a \`--unsafe\` flag that grants every request that fits in what's available (no safety check) and show it
   can deadlock (detect it: all threads waiting, nothing running).

## Report (max 3 pages)

- The algorithm on one example by hand, matching your program's output.
- The run with \`--unsafe\`: how you detected the deadlock and which Coffman conditions held.
- Why the Banker's algorithm is rarely used in real operating systems.`,
    deliverables: ["Source code and Makefile", "Input files, including one that deadlocks with --unsafe", "Sample output logs", "The report (PDF)"],
    rules: C_RULES,
    rubric: [
      { name: "Safety and request algorithms", weight: 35, top: "Correct on hand-checked cases, including requests above need and above available." },
      { name: "Threads and waiting", weight: 25, top: "Waiting threads sleep on a condition variable and wake when releases make them safe; no races." },
      { name: "Deadlock demonstration", weight: 15, top: "--unsafe reliably deadlocks on your file and the program detects and reports it." },
      { name: "Report", weight: 15, top: "Hand-worked example matches the output; clear discussion of real-world use." },
      { name: "Code quality and memory", weight: 10, top: "valgrind clean, clear structure and comments." },
    ],
  },

  // ---------------------------------------------------------------- COMP2002 Unix Systems Programming
  {
    key: "usp-a1", unit: "COMP2002", title: "Rewrite cat, wc and tail with system calls only", hours: 10, minHours: 4, xp: 200,
    brief: `## Scenario

A team building a tiny Linux distribution for routers can't afford the full C library's stdio. You'll write small
versions of three classic tools using **only** \`open\`, \`read\`, \`write\`, \`close\` and \`lseek\` (no \`FILE *\`,
no \`printf\` except for error messages via your own helper).

## Specification

1. \`mycat [-n] [file...]\`: prints files (or standard input with no files); \`-n\` numbers lines.
2. \`mywc [-l|-w|-c] [file...]\`: counts lines, words, bytes like \`wc\`, with a total line for several files.
3. \`mytail [-n N] file\`: prints the last N lines (default 10). For a regular file, **seek near the end and read
   backwards in blocks** instead of reading the whole file.
4. Read in blocks (e.g. 4096 bytes) with your own small buffering layer; never one byte per system call.
5. Handle errors like the real tools: a missing file prints \`mycat: nosuch.txt: No such file or directory\` to
   standard error, the others still print, and the exit status is 1.
6. Must work in pipelines: \`ls -l | ./mywc -l\`.

## Report (max 2 pages)

- Your buffering design.
- A timing table: your tools vs the real ones on a 100 MB file (use \`time\`), and with a 1-byte buffer to show why
  buffering matters.
- How mytail handles a file whose last line has no newline.`,
    deliverables: ["Source code and Makefile", "A test script that compares your output with the real tools on several files", "The report (PDF)"],
    rules: [...C_RULES, "No stdio for normal output: only write(). Error messages may use strerror(errno)."],
    rubric: [
      { name: "Correct output vs the real tools", weight: 35, top: "Byte-for-byte identical to cat -n, wc and tail on all your tests, including empty files and no final newline." },
      { name: "System calls and buffering", weight: 25, top: "Block reads, correct handling of short reads and writes, tail seeks from the end." },
      { name: "Errors and exit status", weight: 15, top: "Messages and exit codes match the real tools; works on stdin and in pipelines." },
      { name: "Testing", weight: 10, top: "An automated comparison script that covers edge cases." },
      { name: "Report", weight: 15, top: "Clear design, real timing numbers and a convincing buffering explanation." },
    ],
  },
  {
    key: "usp-a2", unit: "COMP2002", title: "Parallel grep with a worker pool", hours: 16, minHours: 6, xp: 280,
    brief: `## Scenario

Searching thousands of log files one at a time is slow. You'll build \`pgrep2\`, which splits the work across child
processes and gathers the results through pipes, and which shuts down cleanly when interrupted.

## Specification

1. \`pgrep2 -j N PATTERN file...\` starts **N worker processes** (fork). Each worker gets a share of the files.
2. Workers search line by line for a fixed string (no regex needed; \`-i\` for case-insensitive is a bonus) and send
   results back to the parent **through a pipe** as \`file:line:text\`.
3. The parent reads from all workers' pipes **as results arrive** (use \`select\` or \`poll\`, not one pipe at a time)
   and prints them.
4. \`-t SECONDS\`: a timeout. The parent uses \`SIGALRM\`; on timeout it sends \`SIGTERM\` to all workers, waits for
   them, and prints how many files were finished.
5. Ctrl-C (\`SIGINT\`) in the parent stops everything cleanly: no zombie or orphan processes, no half lines printed.
6. At the end print a summary: matches per worker and total time.

## Report (max 3 pages)

- A diagram of processes, pipes and signals.
- Speed-up with N = 1, 2, 4, 8 on a large set of files (generate them), and why it stops scaling.
- How you made sure lines from different workers never get mixed together (atomic writes and PIPE_BUF).`,
    deliverables: ["Source code and Makefile", "A script that generates test files", "Timing results", "The report (PDF)"],
    rules: [...C_RULES, "Use sigaction, not signal(). Define _POSIX_C_SOURCE before your includes."],
    rubric: [
      { name: "Correct results", weight: 25, top: "Same matches as grep -n on every test, any N." },
      { name: "Processes and pipes", weight: 25, top: "Workers forked and reaped correctly; every unused pipe end closed; poll/select used well." },
      { name: "Signals and shutdown", weight: 20, top: "Timeout and Ctrl-C both stop cleanly with no zombies or mixed output, every time." },
      { name: "Performance analysis", weight: 15, top: "A real speed-up table with a sound explanation of the limit." },
      { name: "Code quality and memory", weight: 15, top: "valgrind clean, clear structure and comments." },
    ],
  },
  {
    key: "usp-a3", unit: "COMP2002", title: "mmake: a tiny make", hours: 18, minHours: 7, xp: 300,
    brief: `## Scenario

You use \`make\` every day. Now write a small one. It brings together data structures (a dependency graph),
files (\`stat\` and modification times) and processes (running each command).

## Specification

1. Read a file \`Mmakefile\` in a simplified format:
   \`\`\`
   target: dep1 dep2
   <TAB>command one
   <TAB>command two
   \`\`\`
   Blank lines and \`#\` comments are allowed. Report syntax errors with the line number.
2. \`mmake [target]\` (default: the first target). Build the dependency graph and detect **cycles** (report them).
3. A target is rebuilt if it doesn't exist or any dependency is **newer** (\`stat\` -> \`st_mtime\`), after its
   dependencies are brought up to date (topological order).
4. Run each command with \`fork\` + \`execvp\` (split on spaces; no shell features needed). Print each command before
   running it. If a command fails (non-zero exit), stop and exit with that status.
5. \`-n\` prints what would run without running it. \`-j 2\` (bonus) runs independent targets in parallel.

## Report (max 3 pages)

- Your graph representation and cycle detection.
- Test cases: up to date, one file touched, a missing dependency, a cycle, a failing command.
- What real make does that yours doesn't, and how hard each would be to add.`,
    deliverables: ["Source code and Makefile (yes, a real Makefile for your make)", "A tests folder with several Mmakefiles and a script that runs them", "The report (PDF)"],
    rules: C_RULES,
    rubric: [
      { name: "Parsing and errors", weight: 15, top: "Handles comments, blank lines, several commands; precise syntax error messages." },
      { name: "Graph, order and cycles", weight: 25, top: "Correct topological order; every cycle detected and reported clearly." },
      { name: "Timestamps and rebuild decisions", weight: 20, top: "Rebuilds exactly what's out of date, nothing more, on all tests." },
      { name: "Running commands", weight: 20, top: "fork/execvp/waitpid correct; stops on failure with the right exit status; -n works." },
      { name: "Testing and report", weight: 20, top: "An automated test script and a clear, honest report." },
    ],
  },

  // ---------------------------------------------------------------- CMPE2000 Data Communications
  {
    key: "net-a1", unit: "CMPE2000", title: "Network addressing design and traffic analysis", hours: 10, minHours: 4, xp: 200,
    brief: `## Scenario

A new private college in Ebene has been given **10.50.0.0/22** and needs a network for: 2 computer labs (60 and 45
devices), staff (28), administration (12), a server room (8), Wi-Fi for students (200) and 3 point-to-point links
between its routers.

## Part A: addressing (40%)

1. A VLSM plan, largest first: subnet, prefix, mask, network, first and last usable, broadcast, and spare space.
2. Show the binary working for two subnets.
3. Could the plan fit in a /23? Prove it either way.

## Part B: physical layer (20%)

The college's backup link is a copper line with 4 kHz bandwidth and a 35 dB signal-to-noise ratio.
4. Its Shannon capacity. 5. How many signal levels the Nyquist formula says are needed to reach that rate.
6. Why the real throughput would be lower.

## Part C: traffic analysis (40%)

Capture your own traffic with Wireshark while loading one website.
7. Identify and screenshot: an ARP exchange, a DNS query and response, a TCP handshake, and the first HTTP or TLS
   message.
8. For one TCP segment, explain every header field you can see.
9. Work out the round-trip time from the handshake timestamps.`,
    deliverables: ["A report (PDF, max 6 pages) with all working shown", "The capture file (.pcapng)"],
    rules: ["Show all working for calculations; answers alone score zero.", "Screenshots must be your own capture, annotated.", "Cite any source you use."],
    rubric: [
      { name: "VLSM plan", weight: 30, top: "Correct, aligned, largest-first plan with all fields; binary working shown." },
      { name: "/23 question", weight: 10, top: "A correct proof with the address count." },
      { name: "Channel calculations", weight: 20, top: "Correct Shannon and Nyquist working with units, and a sensible reason for lower real throughput." },
      { name: "Traffic analysis", weight: 30, top: "All four exchanges found and annotated; header fields explained correctly; RTT worked out." },
      { name: "Presentation", weight: 10, top: "Clear structure, labelled figures, sources cited." },
    ],
  },
  {
    key: "net-a2", unit: "CMPE2000", title: "Framing and error detection simulator", hours: 14, minHours: 5, xp: 250,
    brief: `## Scenario

Before choosing an error detection scheme for a cheap radio link, an engineer wants to see how parity, an Internet
checksum and CRC actually behave on a noisy channel. You'll build the simulator.

## Specification (C, -ansi -pedantic)

1. **Framing**: wrap a message in frames with a FLAG byte (0x7E) at each end and **byte stuffing** (escape 0x7E and
   0x7D with 0x7D followed by the byte XOR 0x20). Write the matching de-framer.
2. **Error detection**: add one of: a parity byte (XOR of all bytes), the 16-bit Internet checksum (one's complement
   sum), or **CRC-16-CCITT** (polynomial 0x1021, initial value 0xFFFF). Test your CRC on the string \`123456789\`: the
   correct result is 0x29B1.
3. **Noisy channel**: flip each bit with probability p (use a seeded random generator so runs repeat). Also a burst
   mode: flip a run of k consecutive bits.
4. Run 100 000 frames per setting and count: errors introduced, errors **detected**, errors **missed**.
5. Output a CSV for p = 0.0001 to 0.01 and bursts k = 1 to 20 for each scheme.

## Report (max 4 pages)

- Graphs of missed errors for each scheme.
- Why parity misses even numbers of flipped bits in a column and CRC catches all bursts of 16 bits or fewer.
- A recommendation for the radio link.`,
    deliverables: ["Source code and Makefile", "CSV results and graphs", "The report (PDF)"],
    rules: C_RULES,
    rubric: [
      { name: "Framing and stuffing", weight: 20, top: "Round-trips every byte value 0x00-0xFF, including runs of flags and escapes." },
      { name: "Error detection schemes", weight: 30, top: "All three correct; CRC matches 0x29B1 on 123456789; checksum matches a hand-worked example." },
      { name: "Channel and experiment", weight: 20, top: "Seeded, repeatable, random and burst modes, enough frames for stable numbers." },
      { name: "Analysis", weight: 20, top: "Graphs and explanations that match the theory; a justified recommendation." },
      { name: "Code quality and memory", weight: 10, top: "valgrind clean, tested, commented." },
    ],
  },

  // ---------------------------------------------------------------- ICTE3002 Human Computer Interface
  {
    key: "hci-a1", unit: "ICTE3002", title: "Heuristic evaluation and redesign of a real app", hours: 10, minHours: 4, xp: 200,
    brief: `## Scenario

Pick an app or website that real Mauritian students use every day (for example a bank or mobile money app, a bus or
delivery app, or a university portal you can reach without sharing anyone's data). The company wants an expert review
and a redesign of its worst screen.

## Tasks

1. Describe the users and their main tasks (who, what, where, on which device).
2. Do a **heuristic evaluation** with Nielsen's 10 heuristics: at least 15 problems, each with a screenshot, the
   heuristic, a severity (0-4) and a recommended fix. Get one other person to evaluate independently and merge your
   lists (say which problems only one of you found).
3. Pick the worst screen and **redesign** it: a paper sketch, then a mid-fidelity wireframe (Figma is free for
   students). Apply at least three principles from the notes (Fitts, Hick, Gestalt, accessibility) and say where.
4. Check your redesign against WCAG AA contrast and tap target size.`,
    deliverables: ["A report (PDF, max 10 pages including screenshots)", "The wireframes (Figma link or images)"],
    rules: ["Blur or remove any personal data in screenshots.", "Severity ratings must be justified, not just numbers.", "Cite the heuristics and any other sources."],
    rubric: [
      { name: "Users and tasks", weight: 10, top: "Specific, realistic users and tasks that shape the rest of the report." },
      { name: "Heuristic evaluation", weight: 35, top: "15+ real problems, correctly matched heuristics, justified severities, two evaluators merged." },
      { name: "Redesign", weight: 30, top: "Clear progression sketch -> wireframe, solves the top problems, principles applied visibly." },
      { name: "Accessibility check", weight: 10, top: "Contrast ratios measured, tap targets checked, fixes made." },
      { name: "Writing and presentation", weight: 15, top: "Well organised, annotated screenshots, concise." },
    ],
  },
  {
    key: "hci-a2", unit: "ICTE3002", title: "Plan, run and analyse a usability study", hours: 14, minHours: 6, xp: 250,
    brief: `## Scenario

You'll run a real, small usability study of your own Bloxy Tuition site on phones, the way a UX researcher would:
a plan, ethics, real participants, measurements and a findings report the developer (you) can act on.

## Tasks

1. **Plan**: goals, 5 realistic tasks with success criteria, metrics (success rate, time on task, errors, SUS), and
   the script you'll read to every participant.
2. **Ethics**: an information sheet and consent form. Participants must be 18 or over for this practice study
   (adult friends or family), so no student data is involved.
3. **Run** it with 5 participants on their own phones, think-aloud, recording notes (and screen recordings only with
   consent).
4. **Analyse**: a table of task success and times, the SUS score for each person and the average, and the top 8
   problems with severity and evidence (quotes, counts).
5. **Recommend**: changes ordered by impact and effort, and how you'd test that they worked.`,
    deliverables: ["A report (PDF, max 12 pages)", "The study plan, script and consent form as appendices", "Your raw data (anonymised)"],
    rules: ["Only adult participants, with signed consent.", "Anonymise everyone (P1-P5).", "Report what happened, including tasks that went fine."],
    rubric: [
      { name: "Study plan", weight: 20, top: "Clear goals, realistic tasks with success criteria, sensible metrics, a neutral script." },
      { name: "Ethics", weight: 10, top: "Proper information sheet and consent, anonymised data." },
      { name: "Data and analysis", weight: 30, top: "Correct SUS scoring, clear metrics tables, problems backed by evidence." },
      { name: "Findings and recommendations", weight: 25, top: "Prioritised, specific fixes tied to evidence, with a plan to verify them." },
      { name: "Report quality", weight: 15, top: "Concise, well structured, readable by a developer in 10 minutes." },
    ],
  },
];
