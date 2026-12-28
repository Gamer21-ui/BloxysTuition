import type { UnitContent } from "./types";
import { NOTES } from "./notes.generated";
import { PROBLEMS } from "./problems";

// What each unit page shows. Unit codes, titles, semesters and requisites live in the database (curtin_units);
// this file holds the teaching: deep topics for Year 2 Semester 1, overviews for the rest (to fill in later).
// A topic's text is the note src/lib/curtin/notes/<CODE>/<id>.md.

const T = (id: string, title: string) => ({ id, title });

export const UNITS: Record<string, UnitContent> = {
  // ---------------------------------------------------------------- Year 2 Semester 1 (deep)
  COMP2006: {
    code: "COMP2006",
    summary: "How an operating system shares one machine between many programs: processes, scheduling, threads, synchronisation, deadlock, memory and files. Expect C labs on Linux and hand-worked scheduling and paging questions.",
    project: "shell",
    topics: [
      T("os-intro", "What an OS does"), T("processes", "Processes and the PCB"), T("scheduling", "CPU scheduling"),
      T("threads", "Threads"), T("sync", "Race conditions and mutexes"), T("condvars", "Condition variables"),
      T("semaphores", "Semaphores"), T("deadlock", "Deadlock"), T("memory", "Memory and paging"),
      T("replacement", "Page replacement"), T("files", "File systems and inodes"),
    ],
  },
  COMP2002: {
    code: "COMP2002",
    summary: "System-level C on Unix: the C you need to be fluent in first, then processes, file descriptors, pipes and signals, the building blocks of every shell and server. Everything compiles with gcc -Wall -ansi -pedantic.",
    project: "shell",
    topics: [
      T("c-ansi", "Strict ANSI C"), T("c-pointers", "Pointers, arrays and sizeof"), T("c-memory", "malloc, free and valgrind"),
      T("c-structs", "Structs and function pointers"), T("c-files", "Files in C"), T("c-tools", "Makefiles, gdb and valgrind"), T("c-strings", "Strings by hand"), T("c-week1", "Break week 1: day by day"),
      T("usp-processes", "Processes: fork, exec, wait"), T("usp-fds", "File descriptors and redirection"),
      T("usp-pipes", "Pipes"), T("usp-signals", "Signals"),
    ],
  },
  CMPE2000: {
    code: "CMPE2000",
    summary: "How data gets from one computer to another, layer by layer: signals and channel limits, frames and errors, IP addressing and subnetting, routing, TCP and UDP, DNS and HTTP, and keeping a network running.",
    project: "netlab",
    topics: [
      T("layers", "Layers: OSI and TCP/IP"), T("physical", "The physical layer"), T("datalink", "Data link layer"),
      T("ip", "IPv4 and subnetting"), T("routing", "Routing and ICMP"), T("transport", "Transport: TCP and UDP"),
      T("apps", "Applications: DNS and HTTP"), T("mgmt", "Network management"),
    ],
  },
  ICTE3002: {
    code: "ICTE3002",
    summary: "Designing technology around people: user-centred design, usability heuristics, the laws behind good layouts, accessibility, and testing designs with real users.",
    project: "hcitest",
    topics: [
      T("hci-ucd", "User-centred design"), T("hci-heuristics", "Usability and Nielsen's heuristics"),
      T("hci-laws", "Fitts's law and friends"), T("hci-access", "Accessibility"), T("hci-eval", "Evaluating a design"),
    ],
  },

  // ---------------------------------------------------------------- Year 2 Semester 2 (overviews for now)
  COMP2000: {
    code: "COMP2000",
    summary: "What happens below C: how data is stored in bits, logic gates, how a CPU runs instructions, assembly, and the memory hierarchy with its caches.",
    uncertain: "Notes built from standard computer systems material and the 2020 handbook. Curtin may use a specific instruction set (x86-64, ARM or MIPS); check the outline.",
    project: "cpu",
    topics: [
      T("cs-data", "Binary, hex and two's complement"), T("cs-float", "Floating point"), T("cs-logic", "Logic gates and circuits"),
      T("cs-cpu", "Inside the CPU"), T("cs-asm", "Reading assembly"), T("cs-memory", "Memory hierarchy and caches"),
    ],
  },
  ISYS2014: {
    code: "ISYS2014",
    summary: "Designing and querying relational databases: keys and constraints, ER modelling, normalisation, SQL from basic to window functions, indexes, and transactions. Your Bloxy site's Supabase is a real example of all of it.",
    uncertain: "Built from standard database material; the unit may use a different database (Oracle or MySQL instead of Postgres). The ideas carry over.",
    project: "studydb",
    topics: [
      T("db-relational", "The relational model and keys"), T("db-er", "ER diagrams"), T("db-normal", "Normalisation"),
      T("db-sql", "SQL queries and joins"), T("db-advanced", "Subqueries, views, window functions and indexes"), T("db-tx", "Transactions and ACID"),
    ],
  },
  COMP2005: {
    code: "COMP2005",
    summary: "A unit of current computing topics that builds on Operating Systems (COMP2006 is its requisite in the 2020 handbook). The notes here are a head start on the systems topics it most likely covers.",
    uncertain: "Not on your official study plan (Dec 2026). Kept as extra reading on VMs, containers and performance, which help in Cloud Computing.",
    project: "perflab",
    topics: [T("ct-approach", "How to approach this unit"), T("ct-virt", "Virtual machines and containers"), T("ct-perf", "Measuring performance")],
  },
  CNCO3001: {
    code: "CNCO3001",
    summary: "Designing networks that meet real needs: requirements and availability, hierarchical design, VLANs and spanning tree, addressing plans with VLSM, routing design, security and QoS. Builds on Data Communications.",
    uncertain: "Built from the 2020 handbook description and standard network design material. Check the outline for the tools used (often Cisco Packet Tracer).",
    project: "campus",
    topics: [
      T("nd-process", "Requirements and availability"), T("nd-hierarchy", "Hierarchical design, VLANs and redundancy"),
      T("nd-addressing", "Addressing plans and VLSM"), T("nd-routing", "Routing, security and QoS design"),
    ],
  },

  // ---------------------------------------------------------------- Year 3 Semester 1
  CNCO3003: {
    code: "CNCO3003",
    summary: "How cloud platforms work and how to build on them: service models, containers, scaling and availability, infrastructure as code, CI/CD and cloud security. Your Vercel and Supabase setup is a real example.",
    uncertain: "Built from standard cloud material; the unit may centre on one provider (AWS, Azure or Google Cloud). Check the outline.",
    project: "cloud",
    topics: [T("cl-models", "Service and deployment models"), T("cl-virt", "Containers in practice"), T("cl-scale", "Scaling, availability and cost"), T("cl-iac", "Infrastructure as code, CI/CD and security")],
  },
  CNCO3000: {
    code: "CNCO3000",
    summary: "Systems spread over many computers: architectures, sockets and RPC, delivery guarantees, logical clocks, replication, consistency, CAP and consensus.",
    uncertain: "Built from the 2020 handbook description and standard distributed systems material. Check the outline.",
    project: "kvstore",
    topics: [T("ds-intro", "What makes distributed systems hard"), T("ds-comm", "Sockets, RPC and messages"), T("ds-time", "Time, clocks and coordination"), T("ds-replication", "Replication, consistency and consensus")],
  },
  ISAD3000: {
    code: "ISAD3000",
    summary: "The first half of a team capstone: forming a team, agile practice, requirements as user stories, design documents and risk management, working like a real software team.",
    uncertain: "Capstone rules (team size, clients, deliverables) change each year. These notes cover the skills every capstone needs.",
    project: "sprint",
    topics: [T("cap-team", "Teams, roles and clients"), T("cap-agile", "User stories, Scrum and git"), T("cap-design", "Requirements, design documents and risk")],
  },
  COMP3010: {
    code: "COMP3010",
    summary: "Teaching computers to learn from data: the ML workflow, regression and gradient descent, classification and how to measure it, and neural networks. The daily maths in the break plan builds toward this.",
    uncertain: "Built from standard ML material; the unit likely uses Python (NumPy, pandas, scikit-learn). Check the outline for tools and the maths level.",
    project: "mlproj",
    topics: [T("ml-intro", "What machine learning is"), T("ml-regression", "Regression and gradient descent"), T("ml-classify", "Classification and evaluation"), T("ml-nn", "Neural networks"), T("maths-logs", "Break maths: indices and logs")],
  },

  // ---------------------------------------------------------------- Year 3 Semester 2
  ISAD3001: {
    code: "ISAD3001",
    summary: "The second half of the capstone: testing at every level, deployment, documentation, the final presentation and reflection.",
    uncertain: "Deliverables change each year; check the outline.",
    project: "ship",
    topics: [T("cap-test", "Testing"), T("cap-ship", "Deploying, documenting and presenting")],
  },
  MGMT3000: {
    code: "MGMT3000",
    summary: "Managing engineering projects and working professionally: planning and scheduling, risk and quality, stakeholders, ethics, law and professional communication.",
    uncertain: "Built from standard engineering management material and the unit's name; check the outline for its assessments.",
    project: "release",
    topics: [T("pm-plan", "Planning and scheduling"), T("pm-risk", "Risk, quality and people"), T("pm-ethics", "Ethics, law and communication")],
  },
  COMM3003: {
    code: "COMM3003",
    summary: "A work placement where you apply your studies in a real organisation, with reflection and reporting.",
    uncertain: "Placement rules (hours, timing, assessment) are set by the unit each year; talk to the placement coordinator early.",
    project: "intern",
    topics: [T("int-find", "Finding a placement"), T("int-reflect", "During the placement and reflective writing")],
  },
  ISEC2002: {
    code: "ISEC2002",
    summary: "Making a server hard to break into: least privilege, patching, SSH and firewalls, logging and safe remote access. On your official plan for S2 2027, and it fits your home server plans.",
    uncertain: "Built from standard hardening material; check the unit outline for the OS and tools it uses.",
    project: "harden",
    topics: [T("sh-basics", "Hardening principles"), T("sh-network", "SSH, firewalls and remote access")],
  },
  ELEC1: {
    code: "ELEC1",
    summary: "Your elective slot in S2 2028. Rename it in the course map once you choose.",
    uncertain: "Your study plan says \"Select one elective\" twice, so it's not clear yet whether you take one elective or two. Confirm with student services.",
    expect: ["Pick from the electives Curtin Mauritius offers that year", "Check its requisites against what you'll have passed by S2 2028"],
  },
  ELEC2: {
    code: "ELEC2",
    summary: "A possible second elective in S2 2028. Unconfirmed: if you only need one elective, set this to Not on my plan.",
    uncertain: "Unconfirmed: your study plan says \"Select one elective\" twice. Ask student services whether that means one or two.",
    expect: ["Confirm with student services whether you need it"],
  },

  // ---------------------------------------------------------------- Year 1 (done)
  COMP1005: { code: "COMP1005", summary: "Programming basics in Python: variables, control flow, functions, files and simple data structures. Done with 99." },
  ISAD1000: { code: "ISAD1000", summary: "How software is built: requirements, design, testing and working in teams. Done." },
  ISEC2001: { code: "ISEC2001", summary: "Security basics: confidentiality, integrity, availability, cryptography and common attacks. Done." },
  COMP1000: { code: "COMP1000", summary: "Unix and C: the shell, permissions, C pointers and memory. The foundation for USP and OS. Done." },
  COMP1002: { code: "COMP1002", summary: "Data structures and algorithms: lists, stacks, queues, trees, graphs, hash tables, heaps and sorting. Done." },
  CMPE2002: { code: "CMPE2002", summary: "Requirements engineering: finding, writing and checking what a system must do. Done." },
  MATH1019: { code: "MATH1019", summary: "Linear algebra and statistics: matrices, complex numbers and probability. Useful again for Machine Learning. Done." },
  NPSC1003: { code: "NPSC1003", summary: "Indigenous science and STEM: other knowledge systems and how science is done. Done." },
};

export function topicBody(code: string, id: string) {
  return NOTES[`${code}/${id}`] ?? "";
}

export function problemsForTopic(code: string, topic: string) {
  return PROBLEMS.filter((p) => p.unit === code && p.topic === topic);
}

/** the notes use ~~~ fences (easier to write inside .md and TS); the site's renderer expects ``` */
export function fences(md: string) {
  return md.replace(/^~~~[a-z]*\s*$/gm, "```");
}
