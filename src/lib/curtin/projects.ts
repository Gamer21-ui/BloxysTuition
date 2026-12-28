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
  {
    key: "cloud", title: "Containerise and deploy your own service", unit: "CNCO3003", emoji: "☁️", level: "Intermediate",
    why: "Cloud units are about running real things. Taking one of your own programs from your PC to a public URL, with monitoring and a budget, covers the whole idea.",
    milestones: [
      { key: "cloud-1", unit: "CNCO3003", xp: 80, title: "Container image", detail: "A multi-stage Containerfile for one of your programs (the echo server is a good pick), small and running as a non-root user." },
      { key: "cloud-2", unit: "CNCO3003", xp: 100, title: "Compose a small stack", detail: "A compose file that runs your service with a Postgres database next to it, with a volume so data survives a restart." },
      { key: "cloud-3", unit: "CNCO3003", xp: 120, title: "Deploy it", detail: "Run it on a free cloud VM or free container host with HTTPS, and only the ports it needs open. Write down every step so you could redo it." },
      { key: "cloud-4", unit: "CNCO3003", xp: 120, title: "Watch it and cap the cost", detail: "Uptime monitoring with an alert, a budget alert on the account, and a one-page note: architecture diagram, cost, and what would break first under load." },
    ],
  },
  {
    key: "kvstore", title: "A replicated key-value store in C", unit: "CNCO3000", emoji: "🔁", level: "Stretch",
    why: "Distributed systems ideas (failures, replication, ordering) only click when you build them. Starting from your own socket code keeps it in C, where you're strong.",
    milestones: [
      { key: "kv-1", unit: "CNCO3000", xp: 100, title: "Multi-client TCP server", detail: "A server that handles several clients at once (fork or poll) with no zombie processes." },
      { key: "kv-2", unit: "CNCO3000", xp: 100, title: "A protocol", detail: "Text commands SET key value, GET key, DEL key with clear replies and error messages; data in a hash table (from DSA)." },
      { key: "kv-3", unit: "CNCO3000", xp: 120, title: "Client and tests", detail: "A client program and a test script that runs 3 clients at once and checks every reply." },
      { key: "kv-4", unit: "CNCO3000", xp: 150, title: "Primary-backup replication", detail: "Every SET and DEL on the primary is forwarded to a backup server before the reply. Show the backup has the same data." },
      { key: "kv-5", unit: "CNCO3000", xp: 150, title: "Failover (stretch)", detail: "When the primary dies, the client switches to the backup. Write down what can be lost or duplicated, and why." },
    ],
  },
  {
    key: "sprint", title: "Run a real sprint on a Bloxy feature", unit: "ISAD3000", emoji: "🏃", level: "Starter",
    why: "The capstone marks process as much as code. Practising a full sprint on your own site means Scrum is familiar before you have a team depending on you.",
    milestones: [
      { key: "sprint-1", unit: "ISAD3000", xp: 80, title: "Backlog", detail: "User stories with acceptance criteria and estimates for one feature, ordered by value (the cap-build-stories problem is a good start)." },
      { key: "sprint-2", unit: "ISAD3000", xp: 80, title: "Sprint plan and board", detail: "A GitHub Projects board (or similar) with the stories you'll finish in 2 weeks and a definition of done." },
      { key: "sprint-3", unit: "ISAD3000", xp: 120, title: "Build it properly", detail: "Each story on a branch with a pull request, a test for the main logic, and a check that it can't be cheated." },
      { key: "sprint-4", unit: "ISAD3000", xp: 100, title: "Review and retrospective", detail: "A demo to a student or friend, their feedback, and a written retrospective: keep, stop, start." },
    ],
  },
  {
    key: "mlproj", title: "Machine learning from scratch", unit: "COMP3010", emoji: "🤖", level: "Intermediate",
    why: "Building the core algorithms by hand before using a library makes the ML unit's maths feel concrete, and the daily break-plan maths was building toward this.",
    milestones: [
      { key: "ml-1", unit: "COMP3010", xp: 80, title: "Explore a dataset", detail: "Load a public dataset with pandas, clean it, and make 4 plots that each tell you something. A short notebook or report." },
      { key: "ml-2", unit: "COMP3010", xp: 120, title: "Regression by hand", detail: "Linear regression with gradient descent in NumPy, then the same with scikit-learn. Compare the results and the loss curves." },
      { key: "ml-3", unit: "COMP3010", xp: 120, title: "A neural network for XOR", detail: "A 2-layer network with backpropagation written by hand in NumPy that learns XOR. Plot the loss falling." },
      { key: "ml-4", unit: "COMP3010", xp: 120, title: "A real classifier", detail: "Train and compare two classifiers (say kNN and a decision tree) with cross-validation, a confusion matrix, precision and recall, and one paragraph on who a wrong prediction could hurt." },
    ],
  },
  {
    key: "ship", title: "Ship your site like a capstone team", unit: "ISAD3001", emoji: "🚀", level: "Intermediate",
    why: "Capstone 2 is about finishing: tests, deployments, docs and a demo. Doing it for your own live site gives you a working example to point to.",
    milestones: [
      { key: "ship-1", unit: "ISAD3001", xp: 100, title: "Automatic checks", detail: "A GitHub Actions workflow that runs the typecheck and tests on every pull request to your repo." },
      { key: "ship-2", unit: "ISAD3001", xp: 100, title: "A staging environment", detail: "A separate free Supabase project for testing, wired to Vercel preview deployments, so changes are tried before production." },
      { key: "ship-3", unit: "ISAD3001", xp: 100, title: "Docs for two readers", detail: "A short user guide with screenshots for students, and an updated developer README." },
      { key: "ship-4", unit: "ISAD3001", xp: 100, title: "A 5-minute demo", detail: "A recorded demo: the problem, a live walkthrough, the architecture, and one hard decision you made." },
    ],
  },
  {
    key: "release", title: "Manage a release properly", unit: "MGMT3000", emoji: "📋", level: "Starter",
    why: "Project management feels abstract until you use it on something you care about. Your tuition site and game have real releases, real users and real risks.",
    milestones: [
      { key: "rel-1", unit: "MGMT3000", xp: 80, title: "Scope and WBS", detail: "What's in and out of the next release, and a work breakdown structure down to 1 to 10 day packages." },
      { key: "rel-2", unit: "MGMT3000", xp: 100, title: "Schedule", detail: "Dependencies, PERT estimates, the critical path and a Gantt chart. Track it weekly against what really happens." },
      { key: "rel-3", unit: "MGMT3000", xp: 100, title: "Risks and stakeholders", detail: "A risk register with responses and a stakeholder plan (students, parents, you)." },
      { key: "rel-4", unit: "MGMT3000", xp: 120, title: "Ethics and privacy review", detail: "Review what personal data your site keeps about students (who are minors) against Mauritius's Data Protection Act 2017 and the ACS code, and list concrete fixes." },
    ],
  },
  {
    key: "intern", title: "Internship ready", unit: "COMM3003", emoji: "💼", level: "Starter",
    why: "A good placement starts months early. You already have real experience and a live product; this turns it into applications that get answered.",
    milestones: [
      { key: "int-1", unit: "COMM3003", xp: 80, title: "CV", detail: "A results-based CV reviewed by the Curtin careers service." },
      { key: "int-2", unit: "COMM3003", xp: 80, title: "Portfolio", detail: "Three pinned GitHub repositories with clear READMEs and screenshots, and a one-page portfolio site linking them." },
      { key: "int-3", unit: "COMM3003", xp: 100, title: "Applications", detail: "Five tailored applications tracked in a sheet: company, role, date, contact, status, follow-up." },
      { key: "int-4", unit: "COMM3003", xp: 100, title: "Mock interview", detail: "A practice interview (careers service or a friend) using your STAR stories and one technical question, with notes on what to improve." },
    ],
  },
  {
    key: "harden", title: "Harden a home server", unit: "ISEC2002", emoji: "🛡️", level: "Intermediate",
    why: "Your home server plans (Tailscale, Jellyfin, game streaming) need a safe base. Practising in a VM first means a mistake never locks you out of your real PC.",
    milestones: [
      { key: "hard-1", unit: "ISEC2002", xp: 80, title: "Audit", detail: "In a VM: what's listening (ss -tulpn), who can sudo, pending updates, and SSH settings. Write down each risk you see." },
      { key: "hard-2", unit: "ISEC2002", xp: 100, title: "Lock the front door", detail: "SSH keys only, no root login, a default-deny firewall that allows just SSH, and all updates applied." },
      { key: "hard-3", unit: "ISEC2002", xp: 100, title: "Watch the door", detail: "fail2ban installed and tested with failed logins from another machine; show the ban and the log lines." },
      { key: "hard-4", unit: "ISEC2002", xp: 120, title: "Reach it safely from outside", detail: "Remote access through Tailscale (or WireGuard) with no ports forwarded on the router, then a before/after report." },
    ],
  },
];

export const ALL_MILESTONES = PROJECTS.flatMap((p) => p.milestones.map((m) => ({ ...m, project: p.key })));
export const projectByKey = (k: string) => PROJECTS.find((p) => p.key === k);
