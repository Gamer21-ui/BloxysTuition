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
      T("c-structs", "Structs and function pointers"), T("c-files", "Files in C"), T("c-tools", "Makefiles, gdb and valgrind"),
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
    summary: "What happens below C: binary and data representation, logic, how a CPU runs instructions, assembly, the memory hierarchy and caches.",
    expect: ["Binary, hex, two's complement and floating point", "Logic gates and simple circuits", "Assembly language and how C becomes machine code", "Caches and the memory hierarchy (connects to OS paging)"],
  },
  ISYS2014: {
    code: "ISYS2014",
    summary: "Designing and querying relational databases: ER modelling, normalisation, SQL, transactions and a bit of how a database stores data.",
    project: "studydb",
    expect: ["ER diagrams and relational schemas", "Normalisation to 3NF (and BCNF)", "SQL: joins, grouping, subqueries, views", "Transactions, ACID and concurrency", "Your Bloxy site's Supabase is a real example of all of these"],
  },
  COMP2005: {
    code: "COMP2005",
    summary: "A unit of current computing topics that builds on Operating Systems (it lists COMP2006 as a requisite in the 2020 handbook). Check the unit outline when it's released.",
    expect: ["Read the outline in Week 0 and add topics here", "Finish Operating Systems first: it's the requisite"],
  },
  CNCO3001: {
    code: "CNCO3001",
    summary: "Designing networks that meet real requirements: topology, addressing plans, routing and switching design, redundancy and security. Builds on Data Communications.",
    expect: ["Requirements to network design", "IP addressing plans and VLSM", "Routing protocols and switching design", "Redundancy and performance", "Needs CMPE2000, COMP1002 and COMP1000"],
  },

  // ---------------------------------------------------------------- Year 3 Semester 1
  CNCO3003: {
    code: "CNCO3003",
    summary: "How cloud platforms work and how to build on them: virtualisation, containers, cloud services and deploying applications. Your Vercel and Supabase setup is a small taste.",
    expect: ["Virtual machines and containers", "IaaS, PaaS and SaaS", "Scaling, availability and cost", "Deploying a real application"],
  },
  CNCO3000: {
    code: "CNCO3000",
    summary: "Systems spread over many computers: communication, naming, consistency, fault tolerance and distributed algorithms.",
    expect: ["Client-server and peer-to-peer designs", "Remote procedure calls and messaging", "Consistency and replication", "Fault tolerance", "Needs CMPE2000 or COMP2000"],
  },
  ISAD3000: {
    code: "ISAD3000",
    summary: "The first half of a team capstone project: requirements, design and the start of the build, working like a real software team.",
    expect: ["Project proposal and requirements", "Design documents", "Team process (agile) and version control", "Needs Database Systems and ISAD1000"],
  },
  COMP3010: {
    code: "COMP3010",
    summary: "Teaching computers to learn from data: regression, classification, model evaluation and neural networks. The daily maths in the break plan builds toward this.",
    expect: ["Linear algebra and statistics (MATH1019 helps)", "Regression and classification", "Overfitting and evaluation", "Neural networks", "Python with NumPy and scikit-learn (likely)"],
  },

  // ---------------------------------------------------------------- Year 3 Semester 2
  ISAD3001: {
    code: "ISAD3001",
    summary: "The second half of the capstone: finish, test and present the system your team started in Capstone 1.",
    expect: ["Build and test", "Final report and presentation", "Needs ISAD3000"],
  },
  MGMT3000: {
    code: "MGMT3000",
    summary: "Managing engineering projects and working professionally: project management, ethics, law, teamwork and communication.",
    expect: ["Project planning and risk", "Ethics and professional responsibility", "Communication and teamwork"],
  },
  COMM3003: {
    code: "COMM3003",
    summary: "A work placement where you apply your studies in a real organisation, with reflection and reporting.",
    expect: ["Find a placement early (your MGI work and your own business are good talking points)", "Reflective reports", "A supervisor's evaluation"],
  },
  ELEC1: {
    code: "ELEC1",
    summary: "Your free elective slot. Rename it in the course map once you choose (Server Hardening, ISEC2002, appears in the 2026 factsheet as an option).",
    expect: ["Check the elective list with student services", "Pick something that fits your plans (security, games, business)"],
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
