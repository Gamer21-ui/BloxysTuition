import type { Assignment } from "./types";

// Mock assignments for Year 2 Semester 2 and Year 3. Fewer per unit than Year 2 Semester 1, and the later units are
// built from Curtin's 2020 handbook and standard material for each subject, so treat their exact focus as a guess.

const C = [
  "Language: ANSI C, gcc -Wall -ansi -pedantic with zero warnings, a Makefile, and valgrind clean.",
  "Comment every function; keep your work in a private GitHub repo with meaningful commits.",
];
const REPORT = ["Cite every source you use.", "Write it yourself: AI tools may help you learn, not write the submission (check the unit's rules)."];

export const ASSIGNMENTS_LATER: Assignment[] = [
  // ---------------------------------------------------------------- COMP2000 Computer Systems
  {
    key: "cs-a1", unit: "COMP2000", title: "Cache simulator", hours: 14, minHours: 5, xp: 250,
    brief: `## Scenario
A chip designer wants to know how cache size, line size and associativity change the hit rate for real programs.

## Specification
1. \`cachesim SIZE LINE WAYS trace.txt\` simulates a cache (sizes in bytes, powers of two; WAYS = 1 is direct mapped).
2. A trace has one hex address per line, with \`R\` or \`W\`. Generate traces with a small C program that records
   the addresses a loop would touch: an array walked row by row, column by column, and a linked list in random order.
3. LRU replacement inside a set; write-back with a dirty bit (count write-backs).
4. Print hits, misses, hit rate and write-backs; \`--sweep\` prints a CSV across sizes 1 KB to 64 KB.
5. Show the tag/index/offset split for the configuration at start-up.

## Report (max 4 pages)
Graphs of hit rate vs size and vs associativity for each trace; why column order and the linked list do badly; the
smallest configuration you'd recommend for the row-order workload.`,
    deliverables: ["Source, Makefile and trace generator", "CSV results and graphs", "Report (PDF)"],
    rules: C,
    rubric: [
      { name: "Correct cache behaviour", weight: 35, top: "Matches hand-worked results on small traces for direct-mapped and 2-way, including write-backs." },
      { name: "Address split and parameters", weight: 15, top: "Tag/index/offset correct for every valid configuration; bad parameters rejected clearly." },
      { name: "Experiments", weight: 20, top: "Three meaningful traces and full sweeps with clear graphs." },
      { name: "Analysis", weight: 20, top: "Locality explains every result; the recommendation follows from the data." },
      { name: "Code quality", weight: 10, top: "valgrind clean, tested, commented." },
    ],
  },
  {
    key: "cs-a2", unit: "COMP2000", title: "Inside numbers: an integer and float inspector", hours: 10, minHours: 4, xp: 200,
    brief: `## Specification
Write \`numinspect\` in ANSI C:
1. \`numinspect int N\`: prints N's 32 bits, hex, unsigned and two's complement meanings, and the result of a left and
   right shift (explain arithmetic vs logical shift for negatives in the report).
2. \`numinspect float X\`: prints the sign, exponent (stored and real) and mantissa fields of the IEEE 754 single,
   **by extracting bits** (copy the float's bytes into an unsigned int with memcpy), and rebuilds the value from the
   fields to show it matches.
3. Detect and label zero, denormals, infinity and NaN.
4. \`numinspect add A B\` adds two ints and reports overflow **without** causing undefined behaviour.

## Report (max 3 pages)
Why 0.1 + 0.2 != 0.3 using your tool's output; how you detected overflow safely.`,
    deliverables: ["Source and Makefile", "A test script with expected outputs", "Report (PDF)"],
    rules: C,
    rubric: [
      { name: "Integer views", weight: 25, top: "Correct bits, hex and both interpretations for every edge case (0, -1, INT_MIN, INT_MAX)." },
      { name: "Float fields", weight: 30, top: "Correct fields and rebuilt values, special values labelled, no undefined behaviour." },
      { name: "Safe overflow detection", weight: 15, top: "Detects every overflow before it happens." },
      { name: "Testing", weight: 15, top: "Automated tests covering the edge cases." },
      { name: "Report", weight: 15, top: "Clear explanations backed by the tool's output." },
    ],
  },

  // ---------------------------------------------------------------- ISYS2014 Database Systems
  {
    key: "db-a1", unit: "ISYS2014", title: "Design a database for a tuition centre", hours: 16, minHours: 6, xp: 280,
    brief: `## Scenario
A tuition centre (like yours, but bigger: 3 branches, 20 tutors, 400 students) needs a database for students and
parents, classes, timetables, attendance, fees and payments, and exam results.

## Tasks
1. Requirements: 10 business rules (e.g. "a class has one tutor at a time", "a parent can have several children").
2. An **ER diagram** with cardinalities and participation.
3. Map it to tables; show the functional dependencies and normalise to **3NF** with reasoning.
4. Create it in Postgres with all keys and constraints (CHECK, NOT NULL, UNIQUE, ON DELETE rules) and realistic
   sample data (at least 200 rows across tables, generated with SQL).
5. Ten queries answering real questions (fees owed per family, attendance under 75%, each tutor's average result,
   a timetable clash check...). At least two use window functions and one a recursive or correlated subquery.
6. Row Level Security so a parent sees only their own children's rows (explain with two test logins or roles).`,
    deliverables: ["Report (PDF, max 12 pages) with the ERD and normalisation", "schema.sql, data.sql, queries.sql", "Screenshots of query results"],
    rules: REPORT,
    rubric: [
      { name: "Requirements and ER diagram", weight: 20, top: "Rules are specific and every one appears correctly in the ERD." },
      { name: "Normalisation", weight: 20, top: "FDs listed; each step to 3NF justified; no anomalies left." },
      { name: "Implementation and constraints", weight: 20, top: "Keys and constraints enforce the business rules; data is realistic." },
      { name: "Queries", weight: 25, top: "All ten correct, readable, and answer real questions; window functions used well." },
      { name: "Security (RLS)", weight: 15, top: "Policies correct and demonstrated with tests." },
    ],
  },
  {
    key: "db-a2", unit: "ISYS2014", title: "Transactions and concurrency lab", hours: 8, minHours: 3, xp: 180,
    brief: `## Tasks
Using two psql sessions side by side on the same database:
1. Show a **lost update** on a coins balance at READ COMMITTED, then prevent it with \`SELECT ... FOR UPDATE\`.
2. Show a **non-repeatable read** at READ COMMITTED and that REPEATABLE READ prevents it.
3. Cause a **deadlock** between two transactions; show Postgres detecting it and explain the message.
4. Under SERIALIZABLE, show a serialisation failure and write the retry loop an application needs.
5. Measure a slow query, add the right index, and show EXPLAIN ANALYZE before and after.

For each: the exact steps in order (T1/T2 timeline), screenshots, and an explanation in your own words.`,
    deliverables: ["Lab report (PDF, max 8 pages)", "The SQL scripts for each experiment"],
    rules: REPORT,
    rubric: [
      { name: "Lost update and locking", weight: 25, top: "Reproduced reliably and fixed, with a clear timeline." },
      { name: "Isolation levels", weight: 25, top: "Both anomalies shown and prevented, explained correctly." },
      { name: "Deadlock and serialisation", weight: 25, top: "Both shown, messages explained, a correct retry loop." },
      { name: "Indexing", weight: 15, top: "Real before/after numbers and a correct explanation of the plan." },
      { name: "Presentation", weight: 10, top: "Easy to follow, screenshots annotated." },
    ],
  },

  // ---------------------------------------------------------------- COMP2005 Computing Topics (best guess)
  {
    key: "ct-a1", unit: "COMP2005", title: "A performance study of your own code", hours: 12, minHours: 5, xp: 220,
    brief: `## Specification
Take your scheduler simulator (or another C program over 300 lines) and run a proper performance study:
1. A benchmark harness that runs each configuration 7 times and reports the median and spread.
2. Profile it (gprof or perf) and identify the top three hot spots with evidence.
3. Make **three separate optimisations** (an algorithm change, a data-layout change for caches, an I/O change),
   measuring each on its own and then combined.
4. Compare -O0, -O2 and -O3.
5. Containerise the benchmark (Podman) so anyone can rerun it, and check the numbers inside vs outside the container.

## Report (max 5 pages)
Method, results tables and graphs, what didn't help and why.`,
    deliverables: ["Code before and after (tagged commits)", "Benchmark scripts and Containerfile", "Report (PDF)"],
    rules: [...C, ...REPORT],
    rubric: [
      { name: "Method", weight: 20, top: "Repeated runs, medians, one change at a time, same flags." },
      { name: "Profiling", weight: 20, top: "Hot spots found with real profiler output." },
      { name: "Optimisations", weight: 30, top: "Three meaningful changes, each measured; correctness kept (same output)." },
      { name: "Reproducibility", weight: 15, top: "Anyone can rerun it from the container; results match within noise." },
      { name: "Report", weight: 15, top: "Honest, includes what didn't work." },
    ],
  },

  // ---------------------------------------------------------------- CNCO3001 Network Systems Design
  {
    key: "nd-a1", unit: "CNCO3001", title: "Network design for a private clinic group", hours: 16, minHours: 6, xp: 280,
    brief: `## Scenario
A clinic group has a main clinic (80 staff devices, 20 medical devices, guest Wi-Fi) and two small branches (15 devices
each). Patient records must never be reachable from guest Wi-Fi, and the main clinic's link must survive one failure.

## Tasks
1. Requirements and traffic analysis, including availability targets.
2. A hierarchical logical design with VLANs, an addressing plan (VLSM from 10.20.0.0/20) and routing (OSPF areas or
   static, justified).
3. Redundancy: two links and a backup gateway at the main clinic; calculate the availability you expect.
4. Security: ACLs, a DMZ for the booking website, guest isolation, management access.
5. Build and test it in Packet Tracer or GNS3. A test table: what you tried, expected, actual. Include a failover test.`,
    deliverables: ["Design report (PDF, max 12 pages)", "The simulator file", "Test results with screenshots"],
    rules: REPORT,
    rubric: [
      { name: "Requirements and design", weight: 20, top: "Specific requirements that clearly drive the design choices." },
      { name: "Addressing and VLANs", weight: 20, top: "Correct, aligned VLSM plan with room to grow; sensible VLANs." },
      { name: "Redundancy and availability", weight: 20, top: "Working failover with a correct availability calculation." },
      { name: "Security", weight: 20, top: "ACLs and DMZ correct; guest isolation proven by tests." },
      { name: "Testing and presentation", weight: 20, top: "Thorough test table, clear diagrams." },
    ],
  },

  // ---------------------------------------------------------------- Year 3
  {
    key: "cl-a1", unit: "CNCO3003", title: "Deploy a resilient web service", hours: 16, minHours: 6, xp: 280,
    brief: `## Specification
Deploy a small web service with a database so it survives the loss of one server:
1. Containerise a small API (any language) and a Postgres database with compose locally.
2. Deploy two app instances behind a load balancer on a cloud provider's free tier or a local multi-VM setup.
3. Health checks: kill one instance and show traffic keeps flowing.
4. Infrastructure as code for at least the app servers (Terraform, Ansible or compose files in git).
5. Monitoring with an alert, and a cost estimate per month at 10x the traffic.`,
    deliverables: ["Repo with code, IaC and a README to redeploy from scratch", "Report (PDF, max 6 pages) with an architecture diagram", "A short video or screenshots of the failover test"],
    rules: [...REPORT, "Never commit secrets: use environment variables or a secrets manager."],
    rubric: [
      { name: "Containers and compose", weight: 20, top: "Small images, non-root, works from a clean clone." },
      { name: "Deployment and load balancing", weight: 25, top: "Two instances behind a balancer, publicly reachable over HTTPS." },
      { name: "Resilience", weight: 20, top: "Failover demonstrated with health checks." },
      { name: "IaC and monitoring", weight: 20, top: "Rebuildable from code; an alert that actually fires." },
      { name: "Report and cost", weight: 15, top: "Clear diagram and a sensible, explained cost estimate." },
    ],
  },
  {
    key: "ds-a1", unit: "CNCO3000", title: "Replicated key-value service with logical clocks", hours: 20, minHours: 8, xp: 320,
    brief: `## Specification (C or a language your unit allows)
1. Three servers, each holding a copy of a key-value store; clients may talk to any of them.
2. Writes are applied in the same order everywhere using **Lamport timestamps** (ties broken by server id) and
   acknowledgements (a totally ordered multicast).
3. Show what goes wrong **without** the ordering: two clients writing the same key on different servers end up with
   different values.
4. Survive one server crashing and restarting (it catches up from the others).
5. A test script that runs concurrent clients and checks all replicas agree at the end.`,
    deliverables: ["Source and build files", "Test scripts and logs", "Report (PDF, max 6 pages)"],
    rules: [...C, ...REPORT],
    rubric: [
      { name: "Networking and protocol", weight: 20, top: "Robust multi-client servers with a clear message format." },
      { name: "Ordering with Lamport clocks", weight: 30, top: "Replicas always agree under concurrent writes; the algorithm explained." },
      { name: "Failure handling", weight: 20, top: "A restarted server catches up correctly." },
      { name: "Testing", weight: 15, top: "Automated concurrent tests that would catch disagreement." },
      { name: "Report", weight: 15, top: "Clear, with the no-ordering counter-example." },
    ],
  },
  {
    key: "cap-a1", unit: "ISAD3000", title: "Capstone proposal and requirements", hours: 12, minHours: 5, xp: 220,
    brief: `## Tasks
Write the proposal a capstone team would hand in for a real idea (a feature set for your Bloxy platform is fine):
1. Problem, users and stakeholders, and why it matters.
2. Scope: in and out, with a MoSCoW priority for each feature.
3. A product backlog of 20 user stories with acceptance criteria and estimates.
4. Non-functional requirements, all measurable.
5. Architecture diagram and technology choices with reasons.
6. A plan: sprints, milestones, a risk register with 8 risks, and a team charter (as if you had 4 teammates).`,
    deliverables: ["Proposal (PDF, max 15 pages)", "The backlog in a board tool (link)"],
    rules: REPORT,
    rubric: [
      { name: "Problem and scope", weight: 20, top: "A real problem, clear users, a realistic scope with priorities." },
      { name: "Backlog quality", weight: 25, top: "INVEST stories with testable criteria and sensible estimates." },
      { name: "Non-functional requirements", weight: 15, top: "All measurable and relevant." },
      { name: "Architecture and technology", weight: 15, top: "A clear diagram and justified choices." },
      { name: "Planning and risk", weight: 25, top: "A believable plan, a useful risk register, a real charter." },
    ],
  },
  {
    key: "ml-a1", unit: "COMP3010", title: "An end-to-end machine learning study", hours: 18, minHours: 7, xp: 300,
    brief: `## Specification (Python)
Pick a public tabular dataset with a clear prediction target.
1. Explore and clean it; explain every cleaning decision.
2. Split train/validation/test properly (no leakage).
3. A baseline (the simplest sensible predictor), then at least three models (one you implement from scratch with
   NumPy, two from scikit-learn).
4. Tune with cross-validation; report the right metrics (and a confusion matrix for classification).
5. Final test-set results, error analysis (where does it fail?), and an ethics section (who could be harmed).`,
    deliverables: ["A notebook or scripts that run from top to bottom", "Report (PDF, max 8 pages)"],
    rules: [...REPORT, "Fix random seeds so results reproduce."],
    rubric: [
      { name: "Data work", weight: 20, top: "Cleaning justified; no leakage; good exploration plots." },
      { name: "Models", weight: 25, top: "A baseline, a correct from-scratch model and two library models." },
      { name: "Evaluation", weight: 25, top: "Proper CV and metrics; test set used once; honest results." },
      { name: "Error analysis and ethics", weight: 15, top: "Specific failure cases and real ethical issues." },
      { name: "Reproducibility and report", weight: 15, top: "Runs end to end with the same numbers; clear writing." },
    ],
  },
  {
    key: "cap-a2", unit: "ISAD3001", title: "Test strategy and release pipeline", hours: 12, minHours: 5, xp: 220,
    brief: `## Tasks
For your Bloxy site (or your capstone code):
1. A test strategy: levels, tools, what's automated, what's manual, and entry/exit criteria for a release.
2. 25 automated tests across unit, integration and end-to-end, including boundary and failure cases.
3. A CI workflow that runs them on every pull request and blocks merging on failure.
4. A staging environment and a written release and rollback procedure, then do a practice rollback.
5. A short user guide and a developer README.`,
    deliverables: ["Repo link with the tests and CI", "Test strategy and procedures (PDF, max 8 pages)", "Evidence of the practice rollback"],
    rules: REPORT,
    rubric: [
      { name: "Test strategy", weight: 20, top: "Clear levels, tools and criteria fitted to the project." },
      { name: "Automated tests", weight: 30, top: "25 meaningful tests including edge and failure cases, all passing." },
      { name: "CI", weight: 15, top: "Runs on every PR and blocks bad merges." },
      { name: "Release and rollback", weight: 20, top: "Staging works; rollback done and timed." },
      { name: "Documentation", weight: 15, top: "Useful to a new user and a new developer." },
    ],
  },
  {
    key: "pm-a1", unit: "MGMT3000", title: "Project plan and professional practice report", hours: 12, minHours: 5, xp: 220,
    brief: `## Scenario
You're the project manager for launching Bloxys Tech Touch's online shop (or another real project of yours) in 12 weeks
with a budget you set.

## Tasks
1. A project charter: goals, scope, stakeholders, constraints.
2. WBS, dependencies with PERT estimates, the critical path and a Gantt chart.
3. A budget and a risk register with responses.
4. A communication plan for each stakeholder.
5. Professional practice: the privacy laws that apply (Mauritius Data Protection Act 2017 for customer data), consumer
   rights, and one ethical dilemma you might face, analysed with the ACS Code of Ethics.`,
    deliverables: ["Report (PDF, max 12 pages)", "The Gantt chart and budget spreadsheet"],
    rules: REPORT,
    rubric: [
      { name: "Charter and scope", weight: 15, top: "Clear, measurable goals and boundaries." },
      { name: "Schedule", weight: 25, top: "Correct critical path and PERT, a realistic Gantt chart." },
      { name: "Budget and risk", weight: 20, top: "A believable budget; risks with real responses." },
      { name: "Communication", weight: 10, top: "Fits each stakeholder." },
      { name: "Law and ethics", weight: 30, top: "Correct, specific legal points and a thoughtful ethics analysis." },
    ],
  },
  {
    key: "sh-a1", unit: "ISEC2002", title: "Server hardening audit and report", hours: 12, minHours: 5, xp: 220,
    brief: `## Scenario
A small company runs one Linux server for its website and files. Audit and harden a copy of it (a VM you build to look
like it: web server, Samba or SFTP, SSH with passwords on, an old package or two).

## Tasks
1. Audit: open ports, services, users and sudo rights, SSH config, file permissions, missing updates, firewall state.
   Rate each finding (likelihood x impact).
2. Harden it: updates, SSH keys only, a default-deny firewall, fail2ban, least-privilege service accounts, SELinux or
   AppArmor enforcing, unneeded services removed.
3. Prove it: before and after scans (ss, an nmap scan from another VM), failed logins blocked.
4. A one-page summary a non-technical owner can act on.`,
    deliverables: ["Audit and hardening report (PDF, max 10 pages)", "Your hardening commands or Ansible playbook"],
    rules: [...REPORT, "Only scan machines you own (your own VMs)."],
    rubric: [
      { name: "Audit", weight: 25, top: "Thorough findings with sensible risk ratings." },
      { name: "Hardening", weight: 30, top: "Every finding addressed with the right control, nothing broken." },
      { name: "Evidence", weight: 20, top: "Clear before/after scans and logs." },
      { name: "Owner summary", weight: 15, top: "Plain-language, prioritised, actionable." },
      { name: "Automation", weight: 10, top: "Repeatable as a script or playbook." },
    ],
  },
];
