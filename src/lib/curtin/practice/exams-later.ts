import type { ExamQuestion } from "./types";

// Exam-style questions for Year 2 Semester 2 and Year 3 (5 or so per unit). Later units are built from the 2020
// handbook and standard material, so the real exam focus may differ. Model answers: exam-keys-later.ts (server only).

const Q = (q: ExamQuestion) => q;

export const EXAMS_LATER: ExamQuestion[] = [
  // COMP2000
  Q({ key: "csx-unsigned", unit: "COMP2000", kind: "check", xp: 10, marks: 2, format: "a decimal number",
    question: "What is the 8-bit pattern `10110100` as an **unsigned** decimal number?", hint: "Add the place values of the 1 bits: 128, 64, 32, 16, 8, 4, 2, 1." }),
  Q({ key: "csx-floatdecode", unit: "COMP2000", kind: "check", xp: 25, marks: 4, format: "a decimal number",
    question: "What decimal value does the IEEE 754 single precision pattern **0x41200000** represent?", hint: "Split into sign (1), exponent (8, bias 127) and fraction (23). 0x41200000 = 0100 0001 0010 0000 ..." }),
  Q({ key: "csx-setindex", unit: "COMP2000", kind: "check", xp: 25, marks: 4, format: "a number of bits",
    question: "A **256 KB, 4-way set-associative** cache has **64-byte** lines and 32-bit addresses. How many **index** bits are there?", hint: "Lines = size / line size; sets = lines / ways; index bits = log2(sets)." }),
  Q({ key: "csx-hazards", unit: "COMP2000", kind: "written", xp: 20, marks: 5,
    question: "Explain how **pipelining** speeds up a CPU, and describe a **data hazard** and a **control hazard** with one way each is handled.", hint: "Production line; an instruction needing a result not ready yet; a branch." }),
  Q({ key: "csx-locality", unit: "COMP2000", kind: "written", xp: 15, marks: 4,
    question: "Explain **temporal** and **spatial** locality, and why they make caches effective. Give a code example of each.", hint: "A loop counter; walking an array." }),

  // ISYS2014
  Q({ key: "dbx-ckey", unit: "ISYS2014", kind: "check", xp: 20, marks: 3, format: "the attribute(s)",
    question: "R(A, B, C, D) has the dependencies A -> B, B -> C and C -> D. What is the **candidate key**?", hint: "Which attribute, followed through the dependencies, gives you all the others?" }),
  Q({ key: "dbx-inner", unit: "ISYS2014", kind: "check", xp: 15, marks: 2, format: "a number",
    question: "`students` has 50 rows and `enrolments` has 120 rows, each pointing at a valid student. How many rows does `students INNER JOIN enrolments ON ...` return?", hint: "Each enrolment matches exactly one student." }),
  Q({ key: "dbx-groups", unit: "ISYS2014", kind: "check", xp: 10, marks: 2, format: "a number",
    question: "`enrolments` has 120 rows spread over 7 different units. How many rows does `SELECT unit_code, count(*) FROM enrolments GROUP BY unit_code` return?", hint: "One row per group." }),
  Q({ key: "dbx-3nf", unit: "ISYS2014", kind: "written", xp: 20, marks: 6,
    question: "Explain **third normal form** with an example table that breaks it, the anomaly it causes, and how to fix it.", hint: "A non-key column that depends on another non-key column." }),
  Q({ key: "dbx-lostupdate", unit: "ISYS2014", kind: "written", xp: 20, marks: 5,
    question: "Describe a **lost update** between two transactions, step by step, and show how `SELECT ... FOR UPDATE` prevents it.", hint: "Both read the same value before either writes." }),

  // COMP2005
  Q({ key: "ctx-profile", unit: "COMP2005", kind: "check", xp: 20, marks: 3, format: "seconds",
    question: "A program takes **40 s**. A profiler shows one function uses **60%** of the time. You make that function **3 times faster**. How long does the program take now?", hint: "Only the 60% part shrinks: 40 x (0.4 + 0.6 / 3)." }),
  Q({ key: "ctx-vmcontainer", unit: "COMP2005", kind: "written", xp: 20, marks: 5,
    question: "Compare a **virtual machine** and a **container**: what each shares with the host, start-up time, isolation, and one situation where you'd choose each.", hint: "Shared kernel or not." }),
  Q({ key: "ctx-bench", unit: "COMP2005", kind: "written", xp: 15, marks: 4,
    question: "List four rules for a fair benchmark and explain why each matters.", hint: "Warm-up, repeats, one change at a time, the optimiser." }),

  // CNCO3001
  Q({ key: "ndx-500", unit: "CNCO3001", kind: "check", xp: 15, marks: 2, format: "a prefix",
    question: "What is the longest prefix that fits **500 hosts**?", hint: "500 + 2 addresses, rounded up to a power of two." }),
  Q({ key: "ndx-fournines", unit: "CNCO3001", kind: "check", xp: 20, marks: 3, format: "minutes",
    question: "How many **minutes** of downtime a year does **99.99%** availability allow (365 days)?", hint: "0.01% of 365 x 24 x 60 minutes." }),
  Q({ key: "ndx-summary21", unit: "CNCO3001", kind: "check", xp: 25, marks: 4, format: "network/prefix",
    question: "Summarise **192.168.16.0/24 to 192.168.23.0/24** (eight networks) into one route.", hint: "16 to 23 in binary share their top 5 bits." }),
  Q({ key: "ndx-stp", unit: "CNCO3001", kind: "written", xp: 15, marks: 4,
    question: "Why do switched networks with redundant links need the **Spanning Tree Protocol**? What happens without it?", hint: "Ethernet frames have no TTL." }),
  Q({ key: "ndx-trunk", unit: "CNCO3001", kind: "written", xp: 15, marks: 4,
    question: "Explain the difference between an **access port** and a **trunk port**, and how traffic gets from one VLAN to another.", hint: "802.1Q tags; a layer 3 device." }),

  // CNCO3003
  Q({ key: "clx-month", unit: "CNCO3003", kind: "check", xp: 20, marks: 3, format: "minutes",
    question: "How many **minutes** of downtime does **99.99%** allow in a **30-day** month?", hint: "0.0001 x 30 x 24 x 60." }),
  Q({ key: "clx-cost", unit: "CNCO3003", kind: "check", xp: 10, marks: 2, format: "dollars",
    question: "A VM costs **$0.05 per hour** and runs all day for **30 days**. What does it cost, in dollars?", hint: "Hours in 30 days x the hourly price." }),
  Q({ key: "clx-models", unit: "CNCO3003", kind: "written", xp: 15, marks: 4,
    question: "Explain **IaaS**, **PaaS** and **SaaS**, with a real example of each and what the customer manages in each.", hint: "Who manages the OS? The runtime? The app?" }),
  Q({ key: "clx-scale", unit: "CNCO3003", kind: "written", xp: 20, marks: 5,
    question: "Compare **vertical** and **horizontal** scaling. Why must an app be **stateless** to scale horizontally?", hint: "Where would a user's session live if requests hit different servers?" }),

  // CNCO3000
  Q({ key: "dsx-recv", unit: "CNCO3000", kind: "check", xp: 20, marks: 3, format: "a number",
    question: "P1's Lamport clock is 3. It **sends** a message to P2 (the send is an event). P2's clock is 6 when the message arrives. What is P2's clock after the receive event?", hint: "The send increments P1 first, so the message carries 4. Receive: max(local, message) + 1." }),
  Q({ key: "dsx-write", unit: "CNCO3000", kind: "check", xp: 20, marks: 3, format: "a number",
    question: "N = 5 replicas and reads go to **R = 2**. What is the smallest **W** that guarantees every read sees the latest write?", hint: "R + W > N." }),
  Q({ key: "dsx-raft6", unit: "CNCO3000", kind: "check", xp: 15, marks: 2, format: "a number",
    question: "How many server failures can a **6-server** Raft cluster survive and still commit?", hint: "A majority of 6 is 4." }),
  Q({ key: "dsx-cap", unit: "CNCO3000", kind: "written", xp: 20, marks: 5,
    question: "Explain the **CAP** theorem and give one system that should choose consistency and one that should choose availability during a partition.", hint: "A bank balance; a likes counter." }),
  Q({ key: "dsx-idem", unit: "CNCO3000", kind: "written", xp: 20, marks: 4,
    question: "Why does **at-least-once** delivery need **idempotent** operations? Give an example of making a non-idempotent operation safe.", hint: "A retried 'add 10 coins' message." }),

  // ISAD3000
  Q({ key: "capx-velocity", unit: "ISAD3000", kind: "check", xp: 15, marks: 2, format: "a number of sprints",
    question: "A team's last three velocities were **18, 22 and 20** points. The backlog left is **100** points. How many sprints should they plan for?", hint: "Average velocity, then backlog / velocity, rounded up." }),
  Q({ key: "capx-story", unit: "ISAD3000", kind: "written", xp: 15, marks: 4,
    question: "Write a user story with three acceptance criteria (Given/When/Then) for 'parents can see their child's attendance'.", hint: "As a ..., I want ..., so that ... Then testable criteria, including one error case." }),
  Q({ key: "capx-events", unit: "ISAD3000", kind: "written", xp: 15, marks: 5,
    question: "Name the Scrum events and the purpose of each.", hint: "Planning, daily, review, retrospective, and the sprint itself." }),

  // COMP3010
  Q({ key: "mlx-acc", unit: "COMP3010", kind: "check", xp: 15, marks: 2, format: "a decimal",
    question: "TP = 40, FP = 10, FN = 10, TN = 140. What is the **accuracy**?", hint: "(TP + TN) / everything." }),
  Q({ key: "mlx-f1", unit: "COMP3010", kind: "check", xp: 20, marks: 3, format: "a decimal, 2 places",
    question: "A model has precision **0.5** and recall **1.0**. What is its **F1** score? (2 decimal places.)", hint: "F1 = 2PR / (P + R)." }),
  Q({ key: "mlx-dist", unit: "COMP3010", kind: "check", xp: 10, marks: 2, format: "a number",
    question: "What is the Euclidean distance between the points (1, 2) and (4, 6)?", hint: "sqrt(dx^2 + dy^2). A 3-4-5 triangle." }),
  Q({ key: "mlx-overfit", unit: "COMP3010", kind: "written", xp: 20, marks: 5,
    question: "What is **overfitting**? How do you detect it, and name three ways to reduce it.", hint: "Compare training and validation error." }),
  Q({ key: "mlx-relu", unit: "COMP3010", kind: "written", xp: 15, marks: 4,
    question: "Why do neural networks need **non-linear** activation functions? What happens with only linear ones?", hint: "A composition of linear functions is..." }),

  // ISAD3001
  Q({ key: "capx-partitions", unit: "ISAD3001", kind: "check", xp: 15, marks: 2, format: "a number",
    question: "A field takes a whole-number mark from 0 to 100. Using **equivalence partitioning**, how many partitions are there (valid and invalid) for the number's range?", hint: "Below the range, inside it, above it." }),
  Q({ key: "capx-levels", unit: "ISAD3001", kind: "written", xp: 15, marks: 4,
    question: "Explain **unit**, **integration** and **end-to-end** tests with an example of each from a web app.", hint: "One function; parts together; a whole user journey." }),
  Q({ key: "capx-rollback", unit: "ISAD3001", kind: "written", xp: 15, marks: 4,
    question: "What should a release **rollback plan** include, and why are database changes the hardest part to roll back?", hint: "Code is easy to redeploy; data that's been changed or deleted isn't." }),

  // MGMT3000
  Q({ key: "pmx-pert", unit: "MGMT3000", kind: "check", xp: 15, marks: 2, format: "days",
    question: "Optimistic **4** days, most likely **6**, pessimistic **14**. What is the PERT expected time?", hint: "(O + 4M + P) / 6." }),
  Q({ key: "pmx-cpm", unit: "MGMT3000", kind: "check", xp: 25, marks: 4, format: "days",
    question: "| Activity | Days | After |\n|---|---|---|\n| A | 3 | (start) |\n| B | 5 | A |\n| C | 2 | A |\n| D | 4 | C |\n| E | 2 | B and D |\n\nWhat is the shortest possible project duration?", hint: "Paths A-B-E and A-C-D-E. The longer one is critical." }),
  Q({ key: "pmx-emv", unit: "MGMT3000", kind: "check", xp: 15, marks: 2, format: "dollars",
    question: "A risk has a **20%** chance of happening and would cost **$5000**. What is its expected monetary value, in dollars?", hint: "Probability x impact." }),
  Q({ key: "pmx-ethics", unit: "MGMT3000", kind: "written", xp: 20, marks: 6,
    question: "Your manager asks you to ship a feature that collects users' contacts without telling them. Using a professional code of ethics, explain what you should do and why.", hint: "Public interest, honesty, privacy law." }),
  Q({ key: "pmx-triple", unit: "MGMT3000", kind: "written", xp: 15, marks: 3,
    question: "Explain the **triple constraint** and what happens when a client adds scope without changing the deadline or budget.", hint: "Something has to give." }),

  // COMM3003
  Q({ key: "intx-star", unit: "COMM3003", kind: "written", xp: 15, marks: 4,
    question: "Answer the interview question 'Tell me about a time you solved a difficult technical problem' using **STAR**.", hint: "Situation, Task, Action (most of it, in 'I'), Result." }),
  Q({ key: "intx-gibbs", unit: "COMM3003", kind: "written", xp: 15, marks: 4,
    question: "Write a short reflection on a mistake you made at work or in a project, using all six stages of **Gibbs' cycle**.", hint: "Description, feelings, evaluation, analysis, conclusion, action plan." }),

  // ISEC2002 (Server Hardening)
  Q({ key: "shx-keyperm", unit: "ISEC2002", kind: "check", xp: 10, marks: 1, format: "octal mode",
    question: "What octal permission mode should a private SSH key file have?", hint: "Only the owner may read and write it." }),
  Q({ key: "shx-sshport", unit: "ISEC2002", kind: "check", xp: 5, marks: 1, format: "a port number",
    question: "Which TCP port does SSH use by default?", hint: "It's in the well-known range, just after Telnet's neighbour FTP." }),
  Q({ key: "shx-depth", unit: "ISEC2002", kind: "written", xp: 15, marks: 4,
    question: "Explain **defence in depth** with three layers you'd use to protect a small company's web server.", hint: "Network, host, application." }),
  Q({ key: "shx-vpn", unit: "ISEC2002", kind: "written", xp: 15, marks: 4,
    question: "Why is reaching a home server through a VPN (like Tailscale or WireGuard) safer than forwarding its ports on the router?", hint: "Who can even attempt to connect?" }),
];
