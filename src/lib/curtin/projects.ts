import type { Project } from "./types";

// Personal projects tied to your account. Each milestone needs a link to the proof (a commit, a doc, a picture)
// and a short note, and they go in order. Keys and XP must match curtin_milestones in 0051_curtin.sql.

export const PROJECTS: Project[] = [
  {
    key: "shell", title: "bsh: your own Unix shell in ANSI C", unit: "COMP2002", emoji: "🐚", level: "Intermediate",
    why: "A shell uses almost every system call USP and OS teach: fork, exec, wait, pipes, dup2 and signals. Building one makes the lectures feel familiar.",
    milestones: [
      { key: "shell-1", unit: "COMP2002", xp: 80, title: "Prompt, parsing and built-ins", detail: "A read loop with a prompt, splits the line into words with no fixed limit, and handles cd (chdir) and exit itself. Compiles clean with -Wall -ansi -pedantic." },
      { key: "shell-2", unit: "COMP2002", xp: 100, title: "Run programs", detail: "fork, execvp and waitpid; prints the exit code of the last command (like echo $?). A bad command name prints an error and doesn't kill the shell." },
      { key: "shell-3", unit: "COMP2002", xp: 100, title: "Redirection", detail: "cmd < in.txt, cmd > out.txt and cmd >> out.txt using open and dup2. Files are closed in every process." },
      { key: "shell-4", unit: "COMP2006", xp: 120, title: "Pipes", detail: "a | b, then any number of commands in a pipeline. Every unused pipe end is closed; valgrind is clean." },
      { key: "shell-5", unit: "COMP2006", xp: 120, title: "Signals and background jobs", detail: "Ctrl-C stops the running command but not the shell (sigaction). cmd & runs in the background and finished jobs are reaped without zombies." },
    ],
  },
  {
    key: "netlab", title: "Home network lab", unit: "CMPE2000", emoji: "🛜", level: "Starter",
    why: "Your Bazzite PC, router and devices are a real network to study. Seeing ARP, DNS and TCP on your own wire makes Data Communications concrete.",
    milestones: [
      { key: "lab-1", unit: "CMPE2000", xp: 80, title: "Map the network", detail: "A diagram of every device at home: router, PCs, phones, TV. Each with its IP, MAC (first half is fine), and wired or Wi-Fi. Mark the subnet and the default gateway." },
      { key: "lab-2", unit: "CMPE2000", xp: 100, title: "Labelled captures", detail: "Wireshark captures of ARP, DNS and a TCP handshake on your own network, with each header field you understand labelled." },
      { key: "lab-3", unit: "CMPE2000", xp: 100, title: "Paths and remote access", detail: "traceroute to 3 sites with each hop explained, plus how Tailscale reaches your PC from outside (what's a tunnel, which addresses it uses)." },
      { key: "lab-4", unit: "CMPE2000", xp: 120, title: "Watch the network", detail: "A small script (C or bash) that pings every device on a schedule and logs when one goes up or down, then a week of its log with what you notice." },
    ],
  },
  {
    key: "studydb", title: "Study tracker database (designed properly)", unit: "ISYS2014", emoji: "🗄️", level: "Starter to intermediate",
    why: "Database Systems is about design: entities, keys, normalisation, SQL. Designing your own study data gives you a real schema to practise on before the unit starts.",
    milestones: [
      { key: "db-1", unit: "ISYS2014", xp: 80, title: "ER diagram", detail: "Entities (unit, semester, session, assessment, mark...), their attributes, keys and relationships with cardinality." },
      { key: "db-2", unit: "ISYS2014", xp: 100, title: "Normalise to 3NF", detail: "Start from one big flat table, show the functional dependencies, and step it to 1NF, 2NF and 3NF with a sentence for each step." },
      { key: "db-3", unit: "ISYS2014", xp: 100, title: "Build it", detail: "CREATE TABLE statements in a free Supabase project (not the tuition one) with primary and foreign keys, NOT NULL and CHECK constraints. Add sample data." },
      { key: "db-4", unit: "ISYS2014", xp: 120, title: "Five reports in SQL", detail: "Queries with JOIN, GROUP BY and HAVING, a subquery, and one window function (like a running total of study hours)." },
      { key: "db-5", unit: "ISYS2014", xp: 120, title: "Security with RLS", detail: "Row Level Security so each user sees only their rows. Compare with how this Curtin section does it (docs/curtin/LEARN.md)." },
    ],
  },
  {
    key: "hcitest", title: "Usability test of Bloxy on phones", unit: "ICTE3002", emoji: "📱", level: "Starter",
    why: "HCI is about testing designs with real people. Your tuition site has real users, so improvements you find help your students too.",
    milestones: [
      { key: "hci-1", unit: "ICTE3002", xp: 80, title: "Personas and tasks", detail: "Two personas based on your real students and 5 tasks to test (like: find today's homework, start a battle)." },
      { key: "hci-2", unit: "ICTE3002", xp: 100, title: "Think-aloud tests", detail: "Test with 3 people on their own phones while they think aloud. Write down where they hesitate, get lost or make mistakes, and how long each task takes." },
      { key: "hci-3", unit: "ICTE3002", xp: 100, title: "Scores and problems", detail: "A SUS score from each tester and a list of problems with severities, matched to Nielsen's heuristics." },
      { key: "hci-4", unit: "ICTE3002", xp: 120, title: "Redesign and retest", detail: "Redesign the worst screen, build it on a branch, and test the same task again. Compare times and SUS before and after." },
    ],
  },
  {
    key: "cpu", title: "A tiny CPU emulator in ANSI C", unit: "COMP2000", emoji: "🧮", level: "Stretch",
    why: "Building a pretend CPU is the fastest way to really understand fetch, decode, execute, registers and machine code. It's also a great portfolio piece.",
    milestones: [
      { key: "cpu-1", unit: "COMP2000", xp: 80, title: "Design the machine", detail: "On paper or in a doc: 4 registers, 256 bytes of memory, a program counter, and 8 instructions (LOAD, STORE, ADD, SUB, JMP, JZ, OUT, HALT) with a bit-level encoding for each." },
      { key: "cpu-2", unit: "COMP2000", xp: 100, title: "Fetch, decode, execute", detail: "emu.c loads a file of hex bytes into memory and runs the loop until HALT. A test program that adds two numbers and prints the result works." },
      { key: "cpu-3", unit: "COMP2000", xp: 120, title: "An assembler", detail: "asm.c turns text like ADD R1, R2 and labels like loop: into your machine code, so you stop hand-writing hex." },
      { key: "cpu-4", unit: "COMP2000", xp: 120, title: "Real programs and a trace", detail: "Run factorial and a counting loop. A -t flag prints every step: PC, instruction, registers. valgrind is clean." },
      { key: "cpu-5", unit: "COMP2000", xp: 150, title: "Stack and functions (stretch)", detail: "Add a stack pointer with PUSH, POP, CALL and RET, then write factorial as a real recursive function in your own assembly." },
    ],
  },
  {
    key: "perflab", title: "Performance lab: make your own code faster", unit: "COMP2005", emoji: "⏱️", level: "Intermediate",
    why: "Measuring before optimising is a skill every systems unit rewards. Using your own shell and scheduler code makes it personal.",
    milestones: [
      { key: "perf-1", unit: "COMP2005", xp: 80, title: "A benchmark harness", detail: "A script that runs a program 5 times, records real/user/sys time with time, and prints the median. Use it on two of your break-plan programs." },
      { key: "perf-2", unit: "COMP2005", xp: 100, title: "Cache experiments", detail: "Row vs column array walks and an array vs linked list sum, at -O0 and -O2, in one table with medians and a short explanation." },
      { key: "perf-3", unit: "COMP2005", xp: 120, title: "Profile and speed up", detail: "Profile your scheduler simulator or marks program with gprof or perf, find the hottest function, and make the whole run at least 2 times faster. Show before and after." },
      { key: "perf-4", unit: "COMP2005", xp: 100, title: "Write it up", detail: "A one-page report: what you measured, what you changed, what didn't work, and what you'd tell a classmate." },
    ],
  },
  {
    key: "campus", title: "Design and build a school network", unit: "CNCO3001", emoji: "🏫", level: "Intermediate",
    why: "Network design is easiest to learn by doing a whole design once: requirements, addresses, VLANs, routing, redundancy and security, all tested in a simulator.",
    milestones: [
      { key: "campus-1", unit: "CNCO3001", xp: 80, title: "Requirements", detail: "A made-up school with 3 buildings: who uses the network, for what, how many devices, and what must never go down. One page." },
      { key: "campus-2", unit: "CNCO3001", xp: 100, title: "Addressing and VLANs", detail: "A VLSM plan and a VLAN table (number, name, subnet, gateway, DHCP range) and a logical diagram with core, distribution and access." },
      { key: "campus-3", unit: "CNCO3001", xp: 120, title: "Build it in a simulator", detail: "Cisco Packet Tracer (free with a Cisco Networking Academy account) or GNS3: switches with VLANs and trunks, inter-VLAN routing and DHCP. Pings work between the right VLANs." },
      { key: "campus-4", unit: "CNCO3001", xp: 120, title: "Routing and redundancy", detail: "OSPF between buildings, a redundant link with spanning tree, and a backup gateway (HSRP or VRRP). Unplug a link and show the network recovers." },
      { key: "campus-5", unit: "CNCO3001", xp: 120, title: "Security and a test report", detail: "ACLs so guests reach only the internet and students can't reach the staff servers. A table of tests: what you tried, what should happen, what did." },
    ],
  },
];

export const ALL_MILESTONES = PROJECTS.flatMap((p) => p.milestones.map((m) => ({ ...m, project: p.key })));
export const projectByKey = (k: string) => PROJECTS.find((p) => p.key === k);
