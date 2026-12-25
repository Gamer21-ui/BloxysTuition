// Cambridge A Level Computer Science 9618 (topics 13-20) question bank. All questions are original, written in Cambridge style for this site; none are taken from past papers or mark schemes.
const chapters = {};

// ---------------------------------------------------------------- 13
chapters["13"] = {
  gaps: "The notes named the data types, file methods and floating-point rules but never showed how to declare and use a record or pointer in Cambridge pseudocode, a worked hash and collision, or a full binary to denary and denary to normalised conversion with two's complement.",
  quick: `## Must-know definitions
- **User-defined data type**: a data type built by the programmer from existing types, when the built-in types cannot model the data.
- **Non-composite type**: defined without reference to other types (enumerated, pointer). **Composite type**: built from other types (record, set, class).
- **Pointer**: a variable that stores the **memory address** of another variable. In Cambridge pseudocode: TYPE TIntPtr = ^INTEGER, MyPtr ← @Number, Value ← MyPtr^.
- **Hashing algorithm**: a calculation on the **record key** that gives the **address** (location) where the record is stored.
- **Collision**: two different keys hash to the same address.
- **Normalised floating point**: the mantissa starts 0.1 (positive) or 1.0 (negative), giving the **maximum precision** for the bits available and a unique representation.

## Common mistakes
- Saying a sequential file is "in the order records arrived". That is **serial**. Sequential = in **key order**.
- Forgetting the exponent is also **two's complement**, so 1110 is -2, not 14.
- Normalising by shifting the mantissa but not changing the exponent (shift left n places = subtract n from the exponent).
- "More mantissa bits gives more range." No: mantissa = **precision**, exponent = **range**.

## Exam technique
- Floating point: write the place values above the mantissa (-1 . 1/2 1/4 1/8 ...), convert the exponent first, then move the binary point.
- To get a negative normalised number: find the positive mantissa, then two's complement it, then check it starts 1.0.
- File questions: always link the method to the **use** (batch processing of all records vs fast lookup of one record).`,
  questions: [
    {
      id: "a-computer-science-13-1",
      part: "13.1",
      paper: "P3",
      cmd: "Write pseudocode",
      marks: 4,
      stem: "Ile Verte Buses runs routes across Mauritius. Each journey is either Express, Normal or School. For every journey the company stores the route number (for example 171), the journey type, the departure time and whether the bus has air conditioning.",
      q: "(a) Write pseudocode to declare an enumerated data type, TJourneyType, for the three journey types. [1]\n(b) Write pseudocode to declare a record type, TJourney, to hold the data for one journey. Use TJourneyType in your answer. [3]",
      scheme: [
        "(a) 1 mark: TYPE TJourneyType = (Express, Normal, School) with brackets and commas",
        "(b) 1 mark: TYPE TJourney ... ENDTYPE structure",
        "1 mark: RouteNumber : INTEGER and DepartureTime : TIME (accept STRING) with DECLARE",
        "1 mark: JourneyType : TJourneyType and AirCon : BOOLEAN",
        "Max 3 for (b). Identifiers must be meaningful",
      ],
      model: `Thinking path: an enumerated type just lists every value it can take, so the three journey types go in brackets. A record groups different fields about ONE journey, so each piece of data in the stem becomes a field with the best data type: route number is a whole number, time is TIME, air conditioning is yes/no so BOOLEAN.

~~~
// (a)
TYPE TJourneyType = (Express, Normal, School)

// (b)
TYPE TJourney
    DECLARE RouteNumber   : INTEGER
    DECLARE JourneyType   : TJourneyType
    DECLARE DepartureTime : TIME
    DECLARE AirCon        : BOOLEAN
ENDTYPE
~~~

Check: one field per item in the stem (4 items, 4 fields), and the new enumerated type is reused inside the record.`,
    },
    {
      id: "a-computer-science-13-2",
      part: "13.1",
      paper: "P3",
      cmd: "Explain",
      marks: 4,
      stem: "A program contains these declarations:\n\n    TYPE TIntPointer = ^INTEGER\n    DECLARE Score : INTEGER\n    DECLARE ScorePtr : TIntPointer",
      q: "(a) State what is stored in ScorePtr after the statement ScorePtr ← @Score is executed. [1]\n(b) Write a pseudocode statement that uses ScorePtr to set Score to 75. [1]\n(c) Explain why a pointer is described as a non-composite data type, and give one reason why programmers use pointers. [2]",
      scheme: [
        "(a) 1 mark: the memory address of (the variable) Score",
        "(b) 1 mark: ScorePtr^ ← 75",
        "(c) 1 mark: it is defined without reference to other data types / holds a single value (an address), not a group of values",
        "1 mark: to build dynamic data structures such as linked lists or trees / to pass a location so the original data can be changed / to access memory directly",
      ],
      model: `(a) ScorePtr holds the **memory address** of the variable Score (not the value in Score).

(b)
~~~
ScorePtr^ ← 75
~~~
The ^ after the pointer means "go to the address it holds", so 75 is written into Score.

(c) A pointer is **non-composite** because it is defined without using other data types and holds a single value, an address. Pointers are used to build **dynamic data structures** such as linked lists, where each node points to the next one in memory.`,
    },
    {
      id: "a-computer-science-13-3",
      part: "13.2",
      paper: "P3",
      cmd: "Describe",
      marks: 5,
      stem: "Lagon Bleu Hotel stores 800 guest records in a random file. Each record has a 5-digit booking number as its key. The address of a record is calculated with the hashing algorithm:\n\n    Address ← BookingNumber MOD 1000",
      q: "(a) Calculate the address for booking number 37412. [1]\n(b) Booking number 52412 is added next. Explain the problem this causes. [2]\n(c) Describe how a record can be found again once it has been stored using an overflow method of your choice. [2]",
      scheme: [
        "(a) 1 mark: 412",
        "(b) 1 mark: 52412 MOD 1000 also gives 412 / same address as 37412",
        "1 mark: this is a collision, the address is already occupied so the record cannot be stored there",
        "(c) Any two, max 2:",
        "Open hashing / linear probing: store it in the next free address (413, 414 ...)",
        "When searching, hash the key, go to that address, compare the key",
        "If the key does not match, search the following addresses in order until the record or an empty slot is found",
        "OR overflow area: store in a separate overflow area, searched serially if the key at the home address does not match",
      ],
      model: `(a) 37412 MOD 1000 = **412**.

(b) 52412 MOD 1000 is also **412**, so it hashes to the same address as 37412. This is a **collision**: address 412 is already occupied, so the new record cannot be written there.

(c) Using **linear probing** (open hashing): the record is stored in the next free address after 412, for example 413. To find it again, hash the key to get 412, read that record and **compare the key**. If it is not 52412, move to the next address and compare again, repeating until the matching key is found (or an empty slot shows it is not in the file).`,
    },
    {
      id: "a-computer-science-13-4",
      part: "13.2",
      paper: "P3",
      cmd: "Justify",
      marks: 4,
      stem: "Rivière Payroll Ltd processes the monthly pay of 2000 workers in one run at the end of each month. Its sister company, Rivière Rentals, lets customers check one car's availability at any time from a website.",
      q: "Justify the most suitable file organisation and access method for each company.",
      scheme: [
        "Payroll, 1 mark: sequential file (records in key order, e.g. employee number) with sequential access",
        "1 mark: every record is processed in one batch run, so reading in order is efficient / no need to jump to single records",
        "Rentals, 1 mark: random (direct access) file using hashing (accept indexed sequential with direct access)",
        "1 mark: one record must be found quickly without reading all the others / fast response needed for an online query",
      ],
      model: `**Rivière Payroll**: a **sequential file** in employee-number order, read with **sequential access**. All 2000 records are processed in one monthly batch run, so reading every record in order is efficient and there is no need to jump straight to one record.

**Rivière Rentals**: a **random file** with **direct access** using a hashing algorithm on the car registration key. A customer asks about one car at a time, so the program must go straight to that record and answer quickly, instead of reading through every record before it.`,
    },
    {
      id: "a-computer-science-13-5",
      part: "13.3",
      paper: "P3",
      cmd: "Calculate",
      marks: 8,
      stem: "A computer stores real numbers in floating-point form using 12 bits: an 8-bit mantissa followed by a 4-bit exponent. Both are in two's complement.",
      q: "(a) Convert this normalised number to denary. Show your working.\n    Mantissa 01101000   Exponent 0011 [2]\n(b) Convert this number to denary.\n    Mantissa 10110000   Exponent 0010 [2]\n(c) Write -3.75 as a normalised floating-point number in this format. Show your working. [3]\n(d) Explain why 0.1 cannot be stored exactly in this format. [1]",
      scheme: [
        "(a) 1 mark: exponent = 3, so 0.1101 becomes 0110.1",
        "1 mark: 6.5",
        "(b) 1 mark: exponent = 2 / mantissa = -1 + 1/4 + 1/8 = -0.625",
        "1 mark: -2.5",
        "(c) 1 mark: 3.75 = 11.11 = 0.1111 x 2^2",
        "1 mark: two's complement of mantissa 01111000 gives 10001000",
        "1 mark: exponent 0010 (whole answer 10001000 0010)",
        "(d) 1 mark: 0.1 in binary is a recurring fraction / cannot be made from a finite sum of powers of 1/2 with 7 bits, so it is rounded (rounding error)",
      ],
      model: `**(a)** Exponent 0011 = +3. Mantissa 0.1101000. Move the binary point 3 places right: 0110.1000.
0110.1 = 4 + 2 + 0.5 = **6.5**

**(b)** Exponent 0010 = +2. Mantissa 1.0110000 with place values -1 . 1/2 1/4 1/8:
-1 + 1/4 + 1/8 = -0.625, then x 2^2 = **-2.5**
(Check by moving the point 2 right: 101.10000 = -4 + 1 + 0.5 = -2.5.)

**(c)** Step 1, the positive number: 3.75 = 11.11 in binary = 0.1111 x 2^2, so mantissa 01111000, exponent 2.
Step 2, make the mantissa negative with two's complement: invert 01111000 to get 10000111, add 1 to get **10001000**.
Step 3, check it is normalised: it starts 1.0, good. Check value: -1 + 1/16 = -0.9375, x 4 = -3.75.
Answer: mantissa **10001000**, exponent **0010**.

**(d)** 0.1 in binary is a **recurring fraction** (0.000110011...), so it cannot be made exactly from the limited mantissa bits. It must be rounded, giving a **rounding error**.`,
    },
  ],
  games: [
    { name: "Point Slider", idea: "A floating-point number is a binary point riding on a mantissa track, and the exponent is a lever that slides it.", how: "Students see a mantissa and exponent. They drag the binary point left or right the right number of places, then type the denary value. In 'normalise' mode the point is stuck and they must shift the bits while the exponent counter updates, scoring only when the pattern starts 0.1 or 1.0 with the same value.", teaches: "13.3" },
    { name: "Hash Hotel", idea: "Guests (records) check into numbered rooms decided by a MOD hash, and collisions must be handled live.", how: "Booking numbers drop in one at a time. Students type the room the hash gives. If the room is taken they choose linear probing or the overflow wing and place the guest. Later rounds ask them to find a guest using the fewest room checks, showing why collisions slow searching.", teaches: "13.2" },
  ],
};

// ---------------------------------------------------------------- 14
chapters["14"] = {
  gaps: "The notes listed the layers and protocols but did not walk through what each layer actually adds when one message travels from host to host, did not define BitTorrent's roles (seed, leech, tracker, swarm) or say why a protocol stack is layered.",
  quick: `## Must-know definitions
- **Protocol**: a set of rules that govern how data is transmitted between devices, so devices from different makers can communicate.
- **Protocol stack**: protocols arranged in layers. Each layer does one job and only passes data to the layer directly above or below, so one layer can be changed without changing the others.
- **Application layer**: provides services to the user's software (HTTP, FTP, SMTP, POP3, IMAP).
- **Transport layer** (TCP): splits data into packets/segments, adds **port numbers** and **sequence numbers**, checks delivery and resends lost packets.
- **Internet layer** (IP): adds **source and destination IP addresses** and routes packets between networks.
- **Link layer**: moves the data across the physical network as frames, using **MAC addresses**.
- **BitTorrent**: a peer-to-peer protocol. **Tracker** = server that keeps a list of peers in the **swarm**. **Seed** = peer with the whole file. **Leech** = peer downloading (or downloading more than it uploads).

## Common mistakes
- Saying SMTP downloads email. SMTP **sends/pushes** mail to a server; POP3 and IMAP **retrieve** it. IMAP keeps mail on the server and syncs devices; POP3 normally downloads and deletes.
- Mixing up IP addresses (Internet layer) and MAC addresses (Link layer).
- Saying circuit switching "sends packets on one route". Circuit switching does not use packets: a **dedicated path** is reserved for the whole call.

## Exam technique
- For "describe how data is sent", go down the stack on the sender (Application to Link), across the network, then up the stack on the receiver. One mark per layer job.
- Compare questions: name the method that suits the use and give the reason tied to that use (real-time needs constant delay; files need efficient, robust delivery).`,
  questions: [
    {
      id: "a-computer-science-14-1",
      part: "14.1",
      paper: "P3",
      cmd: "Explain",
      marks: 3,
      stem: null,
      q: "Explain why the protocols used for communication over the internet are arranged as a layered stack.",
      scheme: [
        "1 mark: each layer has one specific function / the problem is broken into smaller parts",
        "1 mark: a layer only communicates with the layer directly above and below it",
        "1 mark: one layer can be changed or replaced without changing the other layers",
        "1 mark: allows hardware and software from different manufacturers to work together / standardisation",
        "Max 3",
      ],
      model: `Each layer has **one specific job**, so a complicated communication problem is split into smaller parts. A layer only passes data to the layer **directly above or below** it, so a protocol in one layer can be **changed or replaced without affecting the other layers** (for example changing from wired Ethernet to Wi-Fi at the Link layer does not change HTTP). This also lets hardware and software from **different manufacturers** work together because each follows the standard for its layer.`,
    },
    {
      id: "a-computer-science-14-2",
      part: "14.1",
      paper: "P3",
      cmd: "Describe",
      marks: 6,
      stem: "Anjali, in Curepipe, opens the website of DodoCraft, a Mauritian online shop. Her browser sends a request to the DodoCraft web server using the TCP/IP protocol suite.",
      q: "Describe the role of each layer of the TCP/IP stack as Anjali's request is sent from her computer and received by the web server.",
      scheme: [
        "Application, 1 mark: browser creates an HTTP/HTTPS request for the web page",
        "Transport, 1 mark: TCP splits the data into packets/segments and adds sequence numbers and port numbers",
        "1 mark: TCP checks delivery using acknowledgements and resends lost packets",
        "Internet, 1 mark: IP adds source and destination IP addresses to each packet",
        "1 mark: packets are routed across networks by routers, possibly by different routes",
        "Link, 1 mark: data is put into frames with MAC addresses and transmitted over the physical medium",
        "Receiver, 1 mark: the server passes data up the layers in reverse, TCP reorders packets using sequence numbers and the HTTP request goes to the web server software",
        "Max 6",
      ],
      model: `**Sender (Anjali's computer), going down the stack:**
1. **Application layer**: the browser forms an **HTTPS request** for the DodoCraft page.
2. **Transport layer**: **TCP** splits the request into packets, adds **sequence numbers** (so they can be put back in order) and **port numbers** (so the right application gets them). It will wait for **acknowledgements** and resend any lost packet.
3. **Internet layer**: **IP** adds the **source and destination IP addresses**. Routers use the destination address to forward each packet, and packets may take different routes.
4. **Link layer**: each packet is put into a **frame** with **MAC addresses** and sent over the physical connection (Wi-Fi, cable).

**Receiver (DodoCraft server), going up the stack:** the Link layer receives the frames, IP checks the address, TCP **reassembles** the packets in sequence order and acknowledges them, and the Application layer passes the complete HTTP request to the web server software.`,
    },
    {
      id: "a-computer-science-14-3",
      part: "14.1",
      paper: "P3",
      cmd: "Explain",
      marks: 4,
      stem: "A university club in Réduit shares a large open-source game installer with its members using the BitTorrent protocol.",
      q: "Explain how BitTorrent allows a member to download the installer. Use the terms tracker, swarm and seed in your answer.",
      scheme: [
        "1 mark: the file is split into small pieces",
        "1 mark: the member's client contacts a tracker, which gives a list of peers in the swarm that hold the file",
        "1 mark: the client downloads different pieces from several peers at the same time",
        "1 mark: a seed has the complete file and uploads pieces to others",
        "1 mark: as soon as the member has pieces, they upload them to other peers / become a seed when complete",
        "Max 4. Must use at least two of the three terms correctly for full marks",
      ],
      model: `The installer is split into many small **pieces**. The member opens a torrent file and their client contacts the **tracker**, a server that keeps a list of all peers in the **swarm** (every computer sharing this file). The client then downloads **different pieces from several peers at the same time**, which spreads the load. A **seed** is a peer that already has the whole file and only uploads. While downloading, the member's computer also uploads the pieces it already has to others, and once it has every piece it can become a seed itself.`,
    },
    {
      id: "a-computer-science-14-4",
      part: "14.1",
      paper: "P3",
      cmd: "State",
      marks: 3,
      stem: "Kevin reads his work email on his phone and his laptop. He wants the same messages, read or unread, on both devices.",
      q: "(a) State the protocol used to send an email from Kevin's laptop to his mail server. [1]\n(b) State which retrieval protocol Kevin should use and give a reason. [2]",
      scheme: [
        "(a) 1 mark: SMTP",
        "(b) 1 mark: IMAP",
        "1 mark: messages stay on the server and are synchronised, so both devices show the same mail / state (POP3 usually downloads and deletes from the server)",
      ],
      model: `(a) **SMTP** (Simple Mail Transfer Protocol).

(b) **IMAP**, because it keeps the messages **on the mail server** and **synchronises** them, so his phone and laptop show the same emails and the same read/unread status. POP3 normally downloads the mail to one device and removes it from the server.`,
    },
    {
      id: "a-computer-science-14-5",
      part: "14.2",
      paper: "P3",
      cmd: "Discuss",
      marks: 6,
      stem: "Port Louis Telecom carries two kinds of traffic: live voice calls between customers, and large file downloads from a cloud storage service.",
      q: "Discuss whether circuit switching or packet switching is more suitable for each type of traffic.",
      scheme: [
        "Circuit switching description, 1 mark: a dedicated path is set up between the two ends for the whole call",
        "Voice, 1 mark: circuit switching suits voice because data arrives in order with a constant, low delay (no jitter)",
        "Voice drawback, 1 mark: bandwidth is reserved even during silence, wasting capacity / setup time before the call",
        "Packet switching description, 1 mark: data is split into packets with headers, each routed independently through routers",
        "Files, 1 mark: packet switching suits files because the network is shared efficiently / packets can be rerouted around faults",
        "Files, 1 mark: out-of-order or lost packets do not matter because they are reordered and resent before the file is used",
        "Max 6. Max 4 if no judgement for each traffic type",
      ],
      model: `**Live voice calls: circuit switching is more suitable.** A **dedicated path** is reserved between the two callers for the whole call. Every piece of the conversation follows the same path, so it arrives **in order with a constant, small delay**, which matters for real-time speech. The drawback is that the bandwidth stays reserved even when nobody is speaking, and the path must be set up before the call starts.

**File downloads: packet switching is more suitable.** The file is split into **packets**, each with a header (destination address, sequence number), and each is routed independently. Many users share the same links, so the network is used **efficiently**, and packets can be **rerouted** if a link fails. Packets may arrive out of order or be lost, but this does not matter for a file because TCP reorders them and resends missing ones before the file is used.

**Judgement:** circuit switching for the calls (timing matters most), packet switching for downloads (efficiency and reliability matter most).`,
    },
  ],
  games: [
    { name: "Stack Postman", idea: "A message is a parcel that each TCP/IP layer wraps with its own label on the way down and unwraps on the way up.", how: "Students drag the right header (HTTP request, TCP port and sequence number, IP addresses, MAC frame) onto the parcel in the right order at the sender, then remove them in reverse at the receiver. Wrong layer or wrong order bounces the parcel back with a hint about that layer's job.", teaches: "14.1" },
    { name: "Switchboard Rush", idea: "Two networks run side by side: one reserves a whole lit-up path, the other lets packets hop through routers.", how: "Calls and file jobs arrive. Students decide which network gets each job. Circuit jobs block their path until done; packet jobs share links but arrive jumbled and must be reordered. Scoring rewards smooth voice (no delay spikes) and high total throughput, so students feel the trade-off.", teaches: "14.2" },
  ],
};

// ---------------------------------------------------------------- 15
chapters["15"] = {
  gaps: "The notes listed RISC/CISC, Flynn's classes and the Boolean laws but did not show how to count pipeline cycles, what happens to the pipeline on an interrupt, a law-by-law simplification, a K-map with wrap-around groups, or the SR flip-flop's invalid state that the JK flip-flop fixes.",
  quick: `## Must-know definitions
- **Pipelining**: the fetch, decode and execute stages of **different instructions overlap**, so one instruction can finish every clock cycle once the pipeline is full.
- **Interrupt in a pipeline**: instructions already in the pipeline are either completed or flushed, the register contents are saved, then the interrupt service routine is loaded into the pipeline.
- **SIMD**: one instruction is carried out on many data items at the same time (array processors, GPUs). **MIMD**: several processors each run different instructions on different data (multi-core CPUs).
- **Massively parallel computer**: a very large number of processors working together on one problem, linked by a network.
- **Virtual machine**: software that **emulates** a physical computer, so a **guest OS** runs on a **host OS** through a hypervisor.
- **Flip-flop**: a circuit that **stores one bit** and keeps its state until changed. JK flip-flop: when J = K = 1 the output **toggles**, removing the SR invalid state.

## Common mistakes
- Simplifying Boolean expressions without naming the law used at each step: method marks are lost.
- In K-maps: using groups of 3 or 6, or forgetting the map **wraps round** (the four corners can be one group).
- Saying a VM is "faster". It is usually **slower** than real hardware because instructions are translated or managed by the hypervisor.

## Exam technique
- Pipeline cycles (ideal, k stages, n instructions) = k + (n - 1). Without pipelining = k x n.
- K-map: Gray code order 00, 01, 11, 10 on both edges. Make the biggest groups of 1, 2, 4 or 8. For each group, keep only the variables that do not change.
- Full adder: Sum = A XOR B XOR Cin, Carry out = A.B + Cin.(A XOR B). It can be built from two half adders and an OR gate.`,
  questions: [
    {
      id: "a-computer-science-15-1",
      part: "15.1",
      paper: "P3",
      cmd: "Describe",
      marks: 4,
      stem: null,
      q: "Describe four differences between RISC and CISC processors.",
      scheme: [
        "1 mark each, max 4. Must be a comparison (both sides or clearly implied):",
        "RISC has fewer, simpler instructions; CISC has many, more complex instructions",
        "RISC instructions are fixed length; CISC are variable length",
        "RISC instructions take one clock cycle (mostly); CISC instructions may take many cycles",
        "RISC has more general-purpose registers; CISC has fewer",
        "RISC is easier to pipeline; CISC is harder to pipeline",
        "RISC uses fewer addressing modes; CISC has many addressing modes",
        "RISC puts more work on the compiler / programs need more instructions; CISC programs need fewer instructions",
        "RISC is hard-wired control; CISC often uses microprogrammed control",
      ],
      model: `| RISC | CISC |
|---|---|
| A **small set of simple** instructions | A **large set of complex** instructions |
| **Fixed-length** instructions | **Variable-length** instructions |
| Most instructions take **one clock cycle** | Instructions can take **several cycles** |
| **Easy to pipeline** | **Harder to pipeline** |

(Other valid points: RISC has more registers, fewer addressing modes, and needs more instructions per program.)`,
    },
    {
      id: "a-computer-science-15-2",
      part: "15.1",
      paper: "P3",
      cmd: "Explain",
      marks: 5,
      stem: "A RISC processor uses a five-stage pipeline: Instruction Fetch, Instruction Decode, Operand Fetch, Execute, Write Result. Each stage takes one clock cycle.",
      q: "(a) Calculate how many clock cycles are needed to complete 6 instructions with and without pipelining. Assume no stalls. [2]\n(b) Explain what happens to the pipeline when an interrupt occurs. [3]",
      scheme: [
        "(a) 1 mark: without pipelining 5 x 6 = 30 cycles",
        "1 mark: with pipelining 5 + (6 - 1) = 10 cycles",
        "(b) Max 3 from:",
        "1 mark: the processor finishes the instruction(s) currently being executed / instructions in early stages are flushed (discarded)",
        "1 mark: register contents / program counter are saved (on the stack)",
        "1 mark: the interrupt service routine is fetched into the pipeline and executed",
        "1 mark: afterwards registers are restored and the flushed instructions are fetched again",
      ],
      model: `**(a)** Without pipelining each instruction uses all 5 stages before the next starts: 5 x 6 = **30 cycles**.
With pipelining the first instruction takes 5 cycles to fill the pipeline, then one finishes each cycle: 5 + (6 - 1) = **10 cycles**.

**(b)** When an interrupt arrives, the instructions already in the later stages are allowed to finish and the instructions in the earlier stages are **flushed** from the pipeline. The **register contents and program counter are saved** so the current program can resume. The **interrupt service routine** is then fetched into the pipeline and run. When it ends the saved values are restored and the flushed instructions are fetched again.`,
    },
    {
      id: "a-computer-science-15-3",
      part: "15.1",
      paper: "P3",
      cmd: "Explain",
      marks: 4,
      stem: "CodeLagoon, a software company in Ebène, tests its new app on three different operating systems. It uses one powerful server running virtual machines instead of buying three computers.",
      q: "Explain two benefits and two drawbacks to CodeLagoon of using virtual machines.",
      scheme: [
        "Benefits, 1 mark each, max 2:",
        "Several different guest OSs can run on one physical computer, saving hardware cost/space",
        "Each VM is isolated, so a crash or virus in the app being tested does not affect the host or other VMs",
        "A VM can be saved / snapshotted and reset to a clean state quickly for repeated testing",
        "Drawbacks, 1 mark each, max 2:",
        "Performance is slower than on real hardware because the hypervisor manages/translates instructions",
        "The host needs a lot of memory and processing power / resources are shared between VMs",
        "Some hardware behaviour cannot be emulated exactly, so test results may differ from a real machine",
        "Must refer to the testing scenario for full marks",
      ],
      model: `**Benefits**
1. CodeLagoon can run **all three operating systems as guests on one physical server**, so it does not pay for and maintain three computers.
2. Each VM is **isolated**: if the app crashes or corrupts a test OS, the host and the other VMs are unaffected, and the VM can be **reset from a snapshot** for the next test.

**Drawbacks**
1. The app runs **more slowly** in a VM because the hypervisor sits between the guest OS and the hardware, so speed tests may not match a real device.
2. The server needs **a lot of RAM and processing power** because the VMs share its resources; running all three at once may slow every test.`,
    },
    {
      id: "a-computer-science-15-4",
      part: "15.2",
      paper: "P3",
      cmd: "Simplify",
      marks: 4,
      stem: null,
      q: "Use Boolean algebra to simplify the expression X = A.B + A.¬B + ¬A.B. Show your working and name the law used at each step.",
      scheme: [
        "1 mark: A.B + A.¬B = A.(B + ¬B) (distributive law / factorising)",
        "1 mark: = A.1 = A (inverse then identity)",
        "1 mark: A + ¬A.B = (A + ¬A).(A + B) (distributive law)",
        "1 mark: = 1.(A + B) = A + B (inverse then identity)",
        "Accept other valid routes, e.g. A + ¬A.B = A + B quoted as a known redundancy rule, if each step is correct",
      ],
      model: `Thinking path: look for two terms that share a factor. A.B and A.¬B both contain A.

    X = A.B + A.¬B + ¬A.B
      = A.(B + ¬B) + ¬A.B         distributive law
      = A.1 + ¬A.B                inverse law (B + ¬B = 1)
      = A + ¬A.B                  identity law (A.1 = A)
      = (A + ¬A).(A + B)          distributive law (OR over AND)
      = 1.(A + B)                 inverse law
      = A + B                     identity law

Check with a truth table: X is 0 only when A = 0 and B = 0, which is exactly A + B.`,
    },
    {
      id: "a-computer-science-15-5",
      part: "15.2",
      paper: "P3",
      cmd: "Complete",
      marks: 7,
      stem: "A logic circuit has four inputs A, B, C and D. The output X is 1 only for these input combinations (written ABCD):\n0000, 0010, 1000, 1010, 1100, 1101, 1110, 1111",
      q: "(a) Write the unsimplified sum-of-products expression for X (first three terms are enough to show the method, then complete it). [2]\n(b) Complete a Karnaugh map for X. [2]\n(c) Draw loops around the groups and write the simplified expression for X. [3]",
      scheme: [
        "(a) 1 mark: correct form, e.g. ¬A.¬B.¬C.¬D + ¬A.¬B.C.¬D + A.¬B.¬C.¬D ...",
        "1 mark: all eight terms correct",
        "(b) 1 mark: Gray-code labels 00, 01, 11, 10 on both axes",
        "1 mark: all 1s and 0s in the correct cells",
        "(c) 1 mark: group of four corners",
        "1 mark: group of four for the row AB = 11",
        "1 mark: X = ¬B.¬D + A.B",
      ],
      model: `**(a)** One AND term per row where X = 1 (a 0 becomes a NOT):
X = ¬A.¬B.¬C.¬D + ¬A.¬B.C.¬D + A.¬B.¬C.¬D + A.¬B.C.¬D + A.B.¬C.¬D + A.B.¬C.D + A.B.C.¬D + A.B.C.D

**(b)** Rows are AB, columns are CD, both in Gray code:

| AB/CD | 00 | 01 | 11 | 10 |
|---|---|---|---|---|
| **00** | 1 | 0 | 0 | 1 |
| **01** | 0 | 0 | 0 | 0 |
| **11** | 1 | 1 | 1 | 1 |
| **10** | 1 | 0 | 0 | 1 |

**(c)** Groups:
- The **whole row AB = 11** is a group of four. A = 1 and B = 1 never change, C and D do, so this gives **A.B**.
- The **four corners** are a group of four because the map wraps round top to bottom and left to right. In all four, B = 0 and D = 0, so this gives **¬B.¬D**.

**X = ¬B.¬D + A.B**

Check: 1100 is in the AB group, 0010 is a corner, 0101 is in neither, so X = 0, which matches the table.`,
    },
  ],
  games: [
    { name: "Corner Wrap", idea: "A K-map drawn on a cylinder that can also be rolled the other way, so students physically see why edges and corners are neighbours.", how: "Students tap cells to make groups. The map can be rolled (animated) to show wrap-around. Each valid group shows the term it makes as the changing variables fade out. Points for the fewest, largest groups; an invalid group of 3 or 6 flashes red with the reason.", teaches: "15.2" },
    { name: "Pipeline Conveyor", idea: "Instructions are boxes moving along a five-station conveyor belt, one station per clock tick.", how: "Students press 'tick' and feed instructions in. A counter compares pipelined vs one-at-a-time cycles. Random events (a branch, an interrupt) appear; students must choose which boxes to flush and where the interrupt routine enters, then watch the cycle cost.", teaches: "15.1" },
  ],
};

// ---------------------------------------------------------------- 16
chapters["16"] = {
  gaps: "The notes named the process states, scheduling algorithms and compiler stages but did not give the reasons a process changes state, a worked waiting-time comparison, how to test strings against recursive BNF rules, or a step-by-step stack trace for evaluating Reverse Polish notation.",
  quick: `## Must-know definitions
- **Process**: a program that has started running (loaded in memory and being executed).
- **Running to Ready**: the time slice ends or a higher-priority process needs the CPU (interrupt). **Running to Blocked**: the process waits for an event such as I/O. **Blocked to Ready**: the event (I/O) completes. **Ready to Running**: the scheduler gives it the CPU.
- **Paging**: memory is split into fixed-size **frames**; programs into same-size **pages**; a **page table** maps pages to frames.
- **Segmentation**: memory split into variable-size **segments** matching logical parts of the program.
- **Virtual memory**: secondary storage used as if it were main memory; pages not currently needed are swapped out to disk.
- **Disk thrashing**: pages are swapped in and out so often that the processor spends more time swapping than running programs.
- **Reverse Polish notation (RPN)**: postfix notation, the operator comes after its operands, so no brackets are needed. Evaluated with a **stack**.

## Common mistakes
- Saying Blocked goes straight to Running. It must go to **Ready** first.
- Mixing up which is fixed size: **pages** are fixed, **segments** vary.
- In RPN, popping operands in the wrong order for - and /. The **first pop is the right-hand operand**.
- Thinking BNF recursion is a loop in code. It is a rule that refers to itself, which allows any length.

## Exam technique
- Waiting time = time a process spends in the Ready queue before it runs. Average = total / number of processes.
- RPN trace: draw the stack after every symbol. Operand = push. Operator = pop two, calculate, push result.
- BNF validity: say exactly which rule fails and at which character.`,
  questions: [
    {
      id: "a-computer-science-16-1",
      part: "16.1",
      paper: "P3",
      cmd: "Calculate",
      marks: 5,
      stem: "Three processes arrive in the Ready queue at time 0 in the order P1, P2, P3. Their CPU burst times are P1 = 8 ms, P2 = 4 ms, P3 = 2 ms.",
      q: "(a) Calculate the average waiting time if the scheduler uses first come first served (FCFS). [2]\n(b) Calculate the average waiting time if the scheduler uses shortest job first (SJF). [2]\n(c) State one drawback of shortest job first. [1]",
      scheme: [
        "(a) 1 mark: waiting times 0, 8, 12",
        "1 mark: average = 20 / 3 = 6.67 ms (accept 6.7)",
        "(b) 1 mark: order P3, P2, P1 with waiting times 0, 2, 6 (P3 = 0, P2 = 2, P1 = 6)",
        "1 mark: average = 8 / 3 = 2.67 ms (accept 2.7)",
        "(c) 1 mark: long processes may wait indefinitely (starvation) / burst times must be known or estimated in advance",
      ],
      model: `**(a) FCFS**, run in arrival order P1, P2, P3:
- P1 waits 0 ms, runs 0 to 8
- P2 waits 8 ms, runs 8 to 12
- P3 waits 12 ms, runs 12 to 14
Average = (0 + 8 + 12) / 3 = **6.67 ms**

**(b) SJF**, run shortest first P3, P2, P1:
- P3 waits 0 ms, runs 0 to 2
- P2 waits 2 ms, runs 2 to 6
- P1 waits 6 ms, runs 6 to 14
Average = (0 + 2 + 6) / 3 = **2.67 ms**

**(c)** A long process can be **starved**: if short jobs keep arriving it may never get the CPU. (Also, the OS must estimate burst times before they are known.)`,
    },
    {
      id: "a-computer-science-16-2",
      part: "16.1",
      paper: "P3",
      cmd: "Explain",
      marks: 3,
      stem: null,
      q: "A process can be in the running, ready or blocked state. Explain why a process moves:\n(a) from running to blocked [1]\n(b) from blocked to ready [1]\n(c) from running to ready [1]",
      scheme: [
        "(a) 1 mark: it needs to wait for an event / resource, e.g. an I/O operation such as reading from disk or keyboard input",
        "(b) 1 mark: the event it was waiting for has completed, e.g. the I/O has finished",
        "(c) 1 mark: its time slice has ended / it is interrupted (pre-empted) so another process, e.g. a higher-priority one, can use the CPU",
      ],
      model: `(a) **Running to blocked**: the process requests an **I/O operation** (for example reading a file) and cannot continue until it finishes, so it gives up the CPU.

(b) **Blocked to ready**: the **I/O operation has completed**, so the process can continue and joins the ready queue to wait for the CPU.

(c) **Running to ready**: its **time slice has ended** (or an interrupt pre-empts it for a higher-priority process), so the scheduler moves it back to the ready queue.`,
    },
    {
      id: "a-computer-science-16-3",
      part: "16.1",
      paper: "P3",
      cmd: "Describe",
      marks: 6,
      stem: "Shanti's laptop has 8 GB of RAM. She opens a video editor, a browser with many tabs and a game at the same time.",
      q: "(a) Describe how virtual memory using paging allows all three programs to run. [4]\n(b) Explain what is meant by disk thrashing and why it may happen on Shanti's laptop. [2]",
      scheme: [
        "(a) Max 4 from:",
        "1 mark: secondary storage (disk/SSD) is used as an extension of RAM",
        "1 mark: programs are divided into fixed-size pages; RAM into frames of the same size",
        "1 mark: only the pages currently needed are kept in RAM",
        "1 mark: a page table maps each page to a frame / records whether the page is in RAM",
        "1 mark: when a needed page is not in RAM (page fault), a page in RAM is swapped out to disk (using a page replacement algorithm) and the needed page swapped in",
        "(b) 1 mark: pages are swapped between RAM and disk so frequently that the processor spends most of its time swapping and little time running programs",
        "1 mark: because the three large programs together need far more memory than 8 GB, so pages swapped out are soon needed again",
      ],
      model: `**(a)** The OS uses part of the **disk as virtual memory**, so the programs can need more memory than the 8 GB of RAM. Each program is split into fixed-size **pages** and RAM into **frames** of the same size. Only the pages currently being used are loaded into frames; the rest stay on disk. A **page table** records which frame each page is in. When a program needs a page that is not in RAM (a **page fault**), the OS picks a page to remove using a page replacement algorithm, writes it to disk if needed, and loads the required page into the free frame.

**(b)** **Disk thrashing** is when pages are swapped in and out so often that the processor spends **more time swapping than executing** programs, so everything slows down. On Shanti's laptop the editor, browser and game together need much more than 8 GB, so a page that is swapped out is needed again almost straight away.`,
    },
    {
      id: "a-computer-science-16-4",
      part: "16.2",
      paper: "P3",
      cmd: "State",
      marks: 5,
      stem: "A booking code is defined by these Backus-Naur Form rules:\n\n    <digit>  ::= 0|1|2|3|4|5|6|7|8|9\n    <letter> ::= A|B|C|D\n    <code>   ::= <letter><digit> | <letter><code>",
      q: "(a) For each string, state whether it is a valid <code>. Give a reason for each invalid one.\n    (i) AB7   (ii) A12   (iii) E5 [3]\n(b) The rules are changed so a code is exactly one letter followed by one or more digits. Rewrite the rule for <code>. You may add one new rule. [2]",
      scheme: [
        "(a)(i) 1 mark: valid (A followed by <code> B7)",
        "(ii) 1 mark: invalid, only one digit is allowed at the end / after the first digit no more characters are allowed",
        "(iii) 1 mark: invalid, E is not a <letter>",
        "(b) 1 mark: a recursive rule for one or more digits, e.g. <number> ::= <digit> | <digit><number>",
        "1 mark: <code> ::= <letter><number>",
      ],
      model: `Thinking path: <code> is recursive. It is either a letter then one digit (stop), or a letter then another <code>. So a code is **one or more letters followed by exactly one digit**.

**(a)**
- (i) **AB7: valid.** A is a <letter>, then B7 is <letter><digit>, which is a <code>.
- (ii) **A12: invalid.** After A the rest must be a <code>, which must start with a letter, but 1 is a digit. (Only one digit can appear, at the end.)
- (iii) **E5: invalid.** E is not in the <letter> rule (only A to D).

**(b)**

    <number> ::= <digit> | <digit><number>
    <code>   ::= <letter><number>

The new <number> rule calls itself, so it allows one or more digits.`,
    },
    {
      id: "a-computer-science-16-5",
      part: "16.2",
      paper: "P3",
      cmd: "Show",
      marks: 6,
      stem: null,
      q: "(a) Convert the infix expression (A + B) * (C - D) into Reverse Polish notation. [2]\n(b) A = 6, B = 4, C = 9 and D = 7. Show how a stack is used to evaluate your RPN expression. Show the contents of the stack after each symbol is read. [4]",
      scheme: [
        "(a) 1 mark: A B + seen as a unit and C D - as a unit",
        "1 mark: A B + C D - * fully correct",
        "(b) 1 mark: push 6, push 4, then + pops both and pushes 10",
        "1 mark: push 9, push 7",
        "1 mark: - pops 7 then 9 and pushes 9 - 7 = 2 (correct order)",
        "1 mark: * pops 2 and 10, pushes 20; final answer 20",
      ],
      model: `**(a)** Brackets first: (A + B) becomes A B +, (C - D) becomes C D -. Then the * acts on both results:

~~~
A B + C D - *
~~~

**(b)** Rule: operand, push. Operator, pop two (first pop = right operand), calculate, push the result.

| Symbol read | Action | Stack (bottom to top) |
|---|---|---|
| A (6) | push | 6 |
| B (4) | push | 6, 4 |
| + | pop 4, pop 6, 6 + 4 = 10, push | 10 |
| C (9) | push | 10, 9 |
| D (7) | push | 10, 9, 7 |
| - | pop 7, pop 9, 9 - 7 = 2, push | 10, 2 |
| * | pop 2, pop 10, 10 * 2 = 20, push | 20 |

The single value left on the stack is the answer: **20**. Check with infix: (6 + 4) * (9 - 7) = 10 * 2 = 20.`,
    },
  ],
  games: [
    { name: "Scheduler Showdown", idea: "Students are the OS scheduler, dragging processes from a ready queue onto a single CPU while timers tick.", how: "Processes appear with burst times and sometimes request I/O (they turn grey and move to Blocked until a disk light finishes). Each round names an algorithm (FCFS, SJF, round robin, SRT) and the game checks every move against it. At the end it shows average waiting time, so students compare algorithms on the same workload.", teaches: "16.1" },
    { name: "RPN Plate Stack", idea: "A cafeteria plate stack where numbers are plates and operators eat the top two plates and put back one.", how: "An RPN expression scrolls in symbol by symbol. Students tap 'push' or the operator, and must pick which plate is the left operand. Level 2 gives an infix expression and asks them to build the RPN first by dragging tokens, then run it on the stack.", teaches: "16.2" },
  ],
};

// ---------------------------------------------------------------- 17
chapters["17"] = {
  gaps: "The notes said which key signs and which verifies, but did not separate confidentiality (encrypt with the receiver's public key) from authentication (sign with the sender's private key), list what a digital certificate contains, or explain that TLS switches to a symmetric session key after the handshake.",
  quick: `## Must-know definitions
- **Symmetric encryption**: the same secret key encrypts and decrypts. Fast, but the key must be shared safely (**key distribution problem**).
- **Asymmetric encryption**: a mathematically linked **public key** and **private key**. What one key encrypts, only the other can decrypt.
- **Confidentiality**: encrypt with the **receiver's public key**, so only the receiver's private key can decrypt.
- **Digital signature**: a **message digest** (hash) of the message, encrypted with the **sender's private key**. Proves who sent it (authentication) and that it was not changed (integrity).
- **Digital certificate**: an electronic document from a **Certificate Authority (CA)** that links a public key to its owner. Contains: owner's name, owner's **public key**, CA's name, serial number, validity dates, and the **CA's digital signature**.
- **SSL/TLS**: protocols that give secure communication between client and server (encryption + authentication). TLS replaced SSL.
- **Quantum cryptography**: uses properties of photons (for example polarisation) to share a key; eavesdropping changes the photons, so it is detected.

## Common mistakes
- "The message is encrypted with the private key to keep it secret." No: anyone with the public key could read it. Secrecy uses the **receiver's public** key.
- Saying the whole message is encrypted to make a signature. Only the **digest** is encrypted.
- Forgetting that the receiver **recalculates** the digest and **compares** the two.

## Exam technique
- Name the owner of every key: "the **sender's private** key", never just "the private key". One mark per correct step, in order.
- TLS: client hello, server sends certificate, client checks it with the CA, session key agreed, symmetric encryption from then on.`,
  questions: [
    {
      id: "a-computer-science-17-1",
      part: "17.1",
      paper: "P3",
      cmd: "Explain",
      marks: 4,
      stem: "Nadia, in Rose-Hill, wants to send her exam board registration form to Bloxy's College so that only the college can read it. Both use asymmetric encryption.",
      q: "Explain how asymmetric encryption makes sure that only Bloxy's College can read Nadia's form.",
      scheme: [
        "1 mark: the college has a public key and a private key (key pair)",
        "1 mark: the college's public key is shared / Nadia obtains the college's public key",
        "1 mark: Nadia encrypts the form with the college's public key",
        "1 mark: only the college's private key can decrypt it",
        "1 mark: the private key is never shared, so anyone intercepting the form cannot decrypt it",
        "Max 4. Key owner must be stated",
      ],
      model: `Bloxy's College has a **key pair**: a **public key** it gives to anyone and a **private key** it keeps secret. Nadia gets the **college's public key** and uses it to **encrypt** the form. Data encrypted with the college's public key can **only be decrypted with the college's private key**. Because the private key is never shared, anyone who intercepts the ciphertext cannot read it.`,
    },
    {
      id: "a-computer-science-17-2",
      part: "17.1",
      paper: "P3",
      cmd: "Describe",
      marks: 6,
      stem: "Chaumière Law Chambers emails a contract to a client. The client must be sure the contract really came from the law firm and has not been altered on the way.",
      q: "Describe how a digital signature is created by the law firm and checked by the client.",
      scheme: [
        "Creating, 1 mark: the contract is put through a hashing algorithm to produce a message digest",
        "1 mark: the digest is encrypted with the law firm's private key to form the digital signature",
        "1 mark: the contract and signature (and the firm's digital certificate / public key) are sent to the client",
        "Checking, 1 mark: the client decrypts the signature with the law firm's public key to get the original digest",
        "1 mark: the client hashes the received contract with the same algorithm to make a new digest",
        "1 mark: the two digests are compared; if they match, the contract is from the firm and unchanged",
        "Max 6",
      ],
      model: `**Creating the signature (law firm)**
1. The contract is put through a **hashing algorithm**, giving a short **message digest**.
2. The digest is **encrypted with the law firm's private key**. This encrypted digest is the **digital signature**.
3. The contract is sent with the signature (and the firm's digital certificate holding its public key).

**Checking the signature (client)**
4. The client **decrypts the signature with the law firm's public key**, recovering the original digest. This works only if the firm's private key made it, so it proves **who sent it**.
5. The client **hashes the received contract** with the same algorithm, making a new digest.
6. The client **compares** the two digests. If they are the same, the contract **has not been altered**; if they differ, it was changed or did not come from the firm.`,
    },
    {
      id: "a-computer-science-17-3",
      part: "17.1",
      paper: "P3",
      cmd: "Explain",
      marks: 4,
      stem: "TropikPay, an online payment company, needs a digital certificate for its website.",
      q: "(a) Explain how TropikPay obtains a digital certificate. [2]\n(b) State two items of data held in the digital certificate. [2]",
      scheme: [
        "(a) 1 mark: TropikPay sends its public key and proof of identity to a Certificate Authority (CA)",
        "1 mark: the CA checks the identity and then issues the certificate, signed with the CA's private key",
        "(b) 1 mark each, max 2: owner's name/organisation; owner's public key; name of the CA; serial number; validity / expiry date; CA's digital signature; hashing/signing algorithm used",
        "Do not accept 'private key'",
      ],
      model: `**(a)** TropikPay sends its **public key** and **proof of its identity** to a **Certificate Authority**. The CA **verifies** that TropikPay is who it claims to be, then creates the certificate and **signs it with the CA's own private key**, so browsers can check it is genuine.

**(b)** Any two of: TropikPay's **public key**; the **organisation's name**; the **CA's name**; the **validity (expiry) dates**; the **serial number**; the **CA's digital signature**.`,
    },
    {
      id: "a-computer-science-17-4",
      part: "17.1",
      paper: "P3",
      cmd: "Describe",
      marks: 5,
      stem: null,
      q: "Describe how TLS is used to set up a secure connection when a browser connects to a shopping website using HTTPS.",
      scheme: [
        "1 mark: browser (client) contacts the server and requests a secure connection, sending the encryption methods/versions it supports",
        "1 mark: server replies with the chosen method and its digital certificate (containing its public key)",
        "1 mark: browser checks the certificate is valid and issued by a trusted CA",
        "1 mark: a symmetric session key is generated and exchanged securely using asymmetric encryption (e.g. encrypted with the server's public key)",
        "1 mark: all further data is encrypted and decrypted with the session key (symmetric), because it is faster",
        "Max 5",
      ],
      model: `1. The browser sends a request to the server for a secure connection, listing the **TLS versions and encryption methods** it supports.
2. The server chooses a method and sends its **digital certificate**, which contains the server's **public key**.
3. The browser **checks the certificate**: that it is in date, for this website, and signed by a **trusted Certificate Authority**.
4. A **session key** is created and shared securely using **asymmetric encryption** (for example the browser encrypts it with the server's public key, so only the server can decrypt it).
5. From then on all data is encrypted with the **symmetric session key**, because symmetric encryption is much faster for large amounts of data.`,
    },
    {
      id: "a-computer-science-17-5",
      part: "17.1",
      paper: "P3",
      cmd: "Explain",
      marks: 3,
      stem: null,
      q: "Explain how quantum cryptography can detect an eavesdropper, and give one drawback of using it.",
      scheme: [
        "1 mark: the key is sent as photons whose polarisation represents the bits",
        "1 mark: measuring (observing) a photon changes its state, so an eavesdropper introduces errors that the sender and receiver can detect by comparing part of the key",
        "1 mark, drawback: needs specialist, expensive equipment / limited distance (fibre or line of sight) / photons can be lost or changed by noise",
      ],
      model: `The key is sent as a stream of **photons**, with each bit stored in the photon's **polarisation**. Measuring a photon **disturbs its state**, so if an eavesdropper reads the photons, errors appear. The sender and receiver compare part of the key, and a high error rate shows that someone was listening, so the key is thrown away.

Drawback: it needs **specialist, expensive hardware** and only works over **limited distances**.`,
    },
  ],
  games: [
    { name: "Key Courier", idea: "Every player holds a coloured padlock (public) and its matching key (private), and must choose the right lock for each job.", how: "Mission cards say 'send a secret to Ravi' or 'prove this message is from you'. Students pick whose key and which one (public or private) to lock the box or seal the digest. Wrong choices are shown being opened by the eavesdropper. Later missions combine both: sign then encrypt.", teaches: "17.1" },
    { name: "Handshake Builder", idea: "The TLS handshake as a cartoon conversation between a browser and a server, with speech bubbles out of order.", how: "Students drag bubbles (client hello, certificate sent, certificate checked with CA, session key exchanged, encrypted data) into order. A fake-certificate round shows an expired or wrong-site certificate, and they must spot the step where the browser should stop.", teaches: "17.1" },
  ],
};

// ---------------------------------------------------------------- 18
chapters["18"] = {
  gaps: "The notes named Dijkstra, A*, the learning types and back propagation but did not show a Dijkstra working table with updated distances, explain the A* cost f = g + h, or describe what one neuron does (weighted sum, activation) and how back propagation changes the weights.",
  quick: `## Must-know definitions
- **Graph**: a set of **nodes (vertices)** joined by **edges**, which may have **weights** (cost, distance, time). Used in AI to represent states, maps or networks.
- **Dijkstra's algorithm**: finds the **shortest path** from a start node to every other node by always visiting the unvisited node with the smallest known distance.
- **A* algorithm**: like Dijkstra but chooses nodes by **f = g + h**, where g = cost from start so far and h = a **heuristic** estimate of the cost to the goal. Usually explores fewer nodes.
- **Machine learning**: a program improves its performance at a task by learning from data, without being explicitly programmed with the rules.
- **Supervised learning**: trained on **labelled** data (inputs with correct outputs). **Unsupervised**: finds patterns or clusters in **unlabelled** data. **Reinforcement**: an agent learns by trial and error from **rewards and penalties**.
- **Back propagation**: the error between actual and expected output is sent **backwards** through the network and the **weights are adjusted** to reduce it.
- **Regression**: predicting a **continuous numeric value** from the relationship between variables.
- **Deep learning**: machine learning using ANNs with **many hidden layers**.

## Common mistakes
- In Dijkstra, stopping when the goal first gets a distance. It is only final when the goal is **visited** (smallest unvisited).
- Saying AI "thinks like a human". Use the technical description.
- Mixing up classification (a category) and regression (a number).

## Exam technique
- Dijkstra: keep a table of node, distance, previous node, visited. Show every update. Backtrack with the previous column to give the route.
- For learning types, name the type, say what data it uses, then link to the scenario.`,
  questions: [
    {
      id: "a-computer-science-18-1",
      part: "18.1",
      paper: "P3",
      cmd: "Show",
      marks: 6,
      stem: "A delivery app models towns in Mauritius as a graph. The edge weights are travel times in minutes:\nPort Louis-Moka 15, Port Louis-Quatre Bornes 20, Moka-Quatre Bornes 10, Moka-Flacq 30, Moka-Curepipe 18, Quatre Bornes-Curepipe 12, Curepipe-Mahebourg 25, Curepipe-Flacq 28, Flacq-Mahebourg 35",
      q: "Use Dijkstra's algorithm to find the shortest route from Port Louis to Mahebourg. Show your working and state the route and its total time.",
      scheme: [
        "1 mark: Port Louis 0; Moka 15 and Quatre Bornes 20 from Port Louis",
        "1 mark: visiting Moka gives Curepipe 33 and Flacq 45 (Quatre Bornes stays 20)",
        "1 mark: visiting Quatre Bornes updates Curepipe to 32 via Quatre Bornes",
        "1 mark: visiting Curepipe gives Mahebourg 57; Flacq stays 45",
        "1 mark: Flacq visited, Mahebourg stays 57 (80 is larger); Mahebourg visited",
        "1 mark: route Port Louis, Quatre Bornes, Curepipe, Mahebourg, 57 minutes",
      ],
      model: `Rule: visit the unvisited town with the **smallest** distance, then update its neighbours if the new total is smaller.

| Step: visit | Moka | Quatre Bornes | Curepipe | Flacq | Mahebourg |
|---|---|---|---|---|---|
| Port Louis (0) | **15** (PL) | 20 (PL) | - | - | - |
| Moka (15) | done | 20 (25 is worse) | 33 (Moka) | 45 (Moka) | - |
| Quatre Bornes (20) | done | done | **32 (QB)** | 45 | - |
| Curepipe (32) | done | done | done | 45 (60 is worse) | 57 (Cur) |
| Flacq (45) | done | done | done | done | 57 (80 is worse) |
| Mahebourg (57) | | | | | **final** |

Backtrack with the previous-node column: Mahebourg came from Curepipe, Curepipe from Quatre Bornes, Quatre Bornes from Port Louis.

**Route: Port Louis, Quatre Bornes, Curepipe, Mahebourg = 57 minutes.** (Going through Moka and Curepipe would be 58, so the update at Quatre Bornes mattered.)`,
    },
    {
      id: "a-computer-science-18-2",
      part: "18.1",
      paper: "P3",
      cmd: "Explain",
      marks: 3,
      stem: null,
      q: "Explain how the A* algorithm differs from Dijkstra's algorithm and why this can make it faster for finding a route to one destination.",
      scheme: [
        "1 mark: A* uses a heuristic, an estimate of the remaining cost from a node to the goal (e.g. straight-line distance)",
        "1 mark: A* chooses the next node by f = g + h (cost so far plus heuristic); Dijkstra uses only the cost so far",
        "1 mark: so A* is directed towards the goal and explores fewer nodes / does not search in all directions",
      ],
      model: `Dijkstra chooses the next node using only **g**, the cost from the start so far, so it spreads out in every direction. A* adds a **heuristic h**, an estimate of the remaining cost to the goal (for example the straight-line distance), and chooses the node with the smallest **f = g + h**. This steers the search **towards the destination**, so it usually **visits fewer nodes** and finds the route faster.`,
    },
    {
      id: "a-computer-science-18-3",
      part: "18.1",
      paper: "P3",
      cmd: "Identify",
      marks: 6,
      stem: "Three projects at a Mauritian technology park use machine learning:\n(i) A bank trains a system on 50 000 past card payments, each marked 'fraud' or 'genuine', to flag new suspicious payments.\n(ii) A supermarket chain groups its loyalty-card customers by shopping habits without deciding the groups in advance.\n(iii) A robot cleaner for hotel corridors gains points for cleaning tiles and loses points for bumping into walls.",
      q: "Identify the category of machine learning used in each project and explain your choice.",
      scheme: [
        "(i) 1 mark: supervised learning",
        "1 mark: training data is labelled with the correct output (fraud / genuine)",
        "(ii) 1 mark: unsupervised learning",
        "1 mark: data is unlabelled; the system finds patterns / clusters itself",
        "(iii) 1 mark: reinforcement learning",
        "1 mark: the agent learns by trial and error from rewards and penalties to maximise its reward",
      ],
      model: `(i) **Supervised learning**: every training payment is **labelled** with the correct answer (fraud or genuine), so the system learns to map inputs to the known output and then classifies new payments.

(ii) **Unsupervised learning**: the customer data has **no labels**; the system finds **clusters** of customers with similar habits by itself.

(iii) **Reinforcement learning**: the robot is an **agent** that tries actions and receives **rewards** (cleaned tiles) and **penalties** (bumps), learning over time which actions maximise its total reward.`,
    },
    {
      id: "a-computer-science-18-4",
      part: "18.1",
      paper: "P3",
      cmd: "Describe",
      marks: 5,
      stem: null,
      q: "Describe the structure of an artificial neural network and how back propagation is used to train it.",
      scheme: [
        "Structure, max 3:",
        "1 mark: an input layer, one or more hidden layers and an output layer of nodes (neurons)",
        "1 mark: nodes in one layer are connected to nodes in the next, and each connection has a weight",
        "1 mark: each node calculates a weighted sum of its inputs and applies an activation function to give its output",
        "Training, max 3:",
        "1 mark: training data with known expected outputs is fed forward through the network",
        "1 mark: the actual output is compared with the expected output to calculate the error",
        "1 mark: the error is passed backwards through the layers and the weights are adjusted to reduce it",
        "1 mark: this is repeated many times until the error is acceptably small",
        "Max 5",
      ],
      model: `**Structure:** an ANN has an **input layer**, one or more **hidden layers** and an **output layer** of nodes. Each node is connected to the nodes in the next layer and every connection has a **weight**. A node multiplies each input by its weight, **adds them up**, and passes the total through an **activation function** to give its output.

**Back propagation:** training data with **known correct outputs** is fed forward through the network. The actual output is compared with the expected output to find the **error**. The error is then sent **backwards** from the output layer through the hidden layers, and each **weight is adjusted** a little in the direction that reduces the error. This is repeated over many examples until the error is small enough.`,
    },
    {
      id: "a-computer-science-18-5",
      part: "18.1",
      paper: "P3",
      cmd: "Explain",
      marks: 2,
      stem: "An estate agent in Grand Baie wants a system to predict the selling price of a villa from its floor area, number of rooms and distance from the beach.",
      q: "Explain why this is a regression problem.",
      scheme: [
        "1 mark: the output is a continuous numeric value (a price), not a category",
        "1 mark: the system models the relationship between the input variables (area, rooms, distance) and the price to predict new values",
      ],
      model: `The output is a **continuous number** (a price in rupees), not a category such as 'cheap' or 'expensive'. Regression learns the **relationship between the inputs** (floor area, rooms, distance from the beach) **and the price** from past sales, then uses it to predict the price of a new villa.`,
    },
  ],
  games: [
    { name: "Island Courier", idea: "Students are the Dijkstra algorithm delivering parcels across a stylised Mauritius map with changing road times.", how: "Each turn they must choose the next town to visit (it must be the smallest unvisited distance) and type any updated distances into a live table. Traffic events change an edge weight between rounds. An A* mode adds a straight-line 'crow flies' estimate on each town so they can compare how many towns each method visits.", teaches: "18.1" },
    { name: "Train the Neuron", idea: "A single neuron deciding whether to take an umbrella, with weight sliders students tune by hand before a computer does it.", how: "Inputs (cloud cover, humidity, forecast) feed a neuron with adjustable weights and a threshold. Labelled days are shown; each wrong answer shows the error and an arrow suggesting which weight to nudge, imitating back propagation. A final round lets an automatic trainer run so they see the weights settle.", teaches: "18.1" },
  ],
};

// ---------------------------------------------------------------- 19
chapters["19"] = {
  gaps: "The notes gave binary search and factorial code but no insertion sort code, no array-based stack or binary tree code with pointers, no worked recursive trace showing the unwinding, and no guidance on stating Big O in words for a given data size.",
  quick: `## Must-know definitions
- **Big O notation**: describes how the time (or memory) an algorithm needs **grows as the size of the data (n) grows**, usually for the worst case.
- Linear search **O(n)**; binary search **O(log n)**; bubble sort and insertion sort **O(n²)** worst case; accessing an array element **O(1)**.
- **Stack**: LIFO (last in, first out); one pointer to the top. **Queue**: FIFO (first in, first out); front and rear pointers (circular queue reuses space).
- **Linked list**: nodes holding data and a **pointer to the next node**; a start pointer and a free list. **Binary search tree**: each node has a left pointer (smaller values) and right pointer (larger values).
- **Recursion**: a subroutine defined in terms of itself, with a **base case** (stops) and a **general case** (calls itself, moving towards the base case).
- **Stack frame**: on each call, the **return address, parameters and local variables** are pushed onto the call stack; they are popped when the call returns (**unwinding**).

## Common mistakes
- Insertion sort loops that read Array[0] when the position reaches the start. Guard the loop with a flag or check the position first.
- Forgetting to check for **stack full** before push and **stack empty** before pop (or queue full/empty).
- A recursive function with no base case, or a general case that does not get closer to it, causes **stack overflow**.
- Writing a recursive procedure that forgets to RETURN the value of the recursive call.

## Exam technique
- Paper 4: test the edge cases on purpose: empty structure, full structure, one item, item not found.
- Recursion trace: draw each call on a new line going down, then write the returned values coming back up.
- Use the null pointer value given in the question (often -1) and say what it means in a comment.`,
  questions: [
    {
      id: "a-computer-science-19-1",
      part: "19.1",
      paper: "P4",
      cmd: "Write program code",
      marks: 7,
      stem: "Flacq Dolphins Swimming Club stores the 50 m times (in seconds) of its swimmers in a global array:\n\n    DECLARE Times : ARRAY[1:40] OF REAL\n\nNumItems holds how many times are stored.",
      q: "Write a procedure, InsertionSort, that takes NumItems as a parameter and sorts the first NumItems elements of Times into ascending order using an insertion sort.",
      scheme: [
        "1 mark: procedure header with parameter and correct ENDPROCEDURE",
        "1 mark: outer loop from the 2nd element to NumItems",
        "1 mark: store the current element in a temporary variable and set the position to the element before it",
        "1 mark: inner loop that continues while position is valid and the element at position is greater than the stored item",
        "1 mark: shifts elements one place to the right / up",
        "1 mark: decrements position inside the inner loop",
        "1 mark: inserts the stored item at position + 1 after the inner loop",
        "Max 7. Accept equivalent code in Python, Java or VB",
      ],
      model: `**Step 1, understand.** Input: the array and how many items. Output: the same array, smallest time first. Hand test: [5.2, 3.1, 4.0] must become [3.1, 4.0, 5.2].

**Step 2, decompose.** Insertion sort treats the left part as already sorted. For each next item: (1) remember it, (2) shift bigger items in the sorted part one place right, (3) drop the item into the gap.

**Step 3, pseudocode.** I use a Boolean flag so the loop never looks at Times[0], which does not exist.

~~~
PROCEDURE InsertionSort(NumItems : INTEGER)
    DECLARE Index, Position : INTEGER
    DECLARE ItemToInsert : REAL
    DECLARE Placed : BOOLEAN
    FOR Index ← 2 TO NumItems
        ItemToInsert ← Times[Index]          // item to place
        Position ← Index - 1                 // last item of sorted part
        Placed ← FALSE
        WHILE Position >= 1 AND NOT Placed
            IF Times[Position] > ItemToInsert THEN
                Times[Position + 1] ← Times[Position]   // shift right
                Position ← Position - 1
            ELSE
                Placed ← TRUE
            ENDIF
        ENDWHILE
        Times[Position + 1] ← ItemToInsert   // drop into the gap
    NEXT Index
ENDPROCEDURE
~~~

**Step 4, trace** with [5.2, 3.1, 4.0]:

| Index | ItemToInsert | Array after pass |
|---|---|---|
| 2 | 3.1 | 5.2 shifts right, 3.1 goes to position 1: [3.1, 5.2, 4.0] |
| 3 | 4.0 | 5.2 shifts right, 3.1 is not bigger so stop: [3.1, 4.0, 5.2] |

Boundary check: if NumItems = 1 the FOR loop does not run, which is correct (one item is already sorted).

**Python** (0-indexed list):

~~~
def insertion_sort(times, num_items):
    for index in range(1, num_items):
        item = times[index]
        position = index - 1
        while position >= 0 and times[position] > item:
            times[position + 1] = times[position]
            position -= 1
        times[position + 1] = item
~~~

(Python's 'and' stops early, so times[-1] is never compared.)`,
    },
    {
      id: "a-computer-science-19-2",
      part: "19.1",
      paper: "P4",
      cmd: "Write program code",
      marks: 7,
      stem: "A student in Mahebourg is writing a note-taking app with an undo feature. Each action is stored as a string on a stack implemented with a global 1D array:\n\n    CONSTANT MaxSize = 10\n    DECLARE Stack : ARRAY[0:9] OF STRING\n    DECLARE TopPointer : INTEGER\n\nTopPointer is -1 when the stack is empty.",
      q: "(a) Write a function, Push, that takes a string parameter, adds it to the stack if there is space, and returns TRUE if it was added or FALSE if the stack is full. [4]\n(b) Write a function, Pop, that removes and returns the item on top of the stack. It returns an empty string if the stack is empty. [3]",
      scheme: [
        "(a) 1 mark: function header with STRING parameter, RETURNS BOOLEAN",
        "1 mark: checks if the stack is full (TopPointer = MaxSize - 1, or 9)",
        "1 mark: if not full, increments TopPointer then stores the item at Stack[TopPointer]",
        "1 mark: returns TRUE when added and FALSE when full",
        "(b) 1 mark: checks for empty stack (TopPointer = -1) and returns empty string",
        "1 mark: stores Stack[TopPointer] in a local variable",
        "1 mark: decrements TopPointer and returns the stored item",
      ],
      model: `**Understand.** A stack is LIFO: the last action done is the first one undone. TopPointer always points at the top item; -1 means empty and 9 means full (indexes 0 to 9).

**Decompose.** Push: check full, move the pointer up, store. Pop: check empty, read the top, move the pointer down, return.

~~~
FUNCTION Push(NewAction : STRING) RETURNS BOOLEAN
    IF TopPointer = MaxSize - 1 THEN
        RETURN FALSE                      // stack full
    ELSE
        TopPointer ← TopPointer + 1       // move up first
        Stack[TopPointer] ← NewAction
        RETURN TRUE
    ENDIF
ENDFUNCTION

FUNCTION Pop() RETURNS STRING
    DECLARE TopItem : STRING
    IF TopPointer = -1 THEN
        RETURN ""                         // stack empty
    ELSE
        TopItem ← Stack[TopPointer]
        TopPointer ← TopPointer - 1
        RETURN TopItem
    ENDIF
ENDFUNCTION
~~~

**Check.** Start with TopPointer = -1. Push "type A": pointer 0, Stack[0] = "type A". Pop: returns "type A", pointer -1. Pop again: returns "" (empty case). Ten pushes fill indexes 0 to 9; the 11th returns FALSE.

**Python:**

~~~
MAX_SIZE = 10
stack = [""] * MAX_SIZE
top_pointer = -1

def push(new_action):
    global top_pointer
    if top_pointer == MAX_SIZE - 1:
        return False
    top_pointer += 1
    stack[top_pointer] = new_action
    return True

def pop():
    global top_pointer
    if top_pointer == -1:
        return ""
    top_item = stack[top_pointer]
    top_pointer -= 1
    return top_item
~~~`,
    },
    {
      id: "a-computer-science-19-3",
      part: "19.1",
      paper: "P3",
      cmd: "Explain",
      marks: 4,
      stem: "The Mauritius Revenue Office searches a sorted file of 1 000 000 taxpayer records.",
      q: "(a) State the worst-case time complexity, in Big O notation, of a linear search and of a binary search. [2]\n(b) Explain what these complexities mean for searching the 1 000 000 records. [2]",
      scheme: [
        "(a) 1 mark: linear search O(n)",
        "1 mark: binary search O(log n)",
        "(b) 1 mark: linear search may need up to 1 000 000 comparisons / time grows in direct proportion to the number of records",
        "1 mark: binary search halves the records each time, so needs at most about 20 comparisons (2^20 is just over 1 000 000) / time grows very slowly as records are added",
      ],
      model: `**(a)** Linear search: **O(n)**. Binary search: **O(log n)**.

**(b)** O(n) means the worst-case time grows **in direct proportion** to the number of records: a linear search might check all **1 000 000** records. O(log n) means each comparison **halves** the records left, so a binary search needs at most about **20** comparisons, because 2^20 is just over one million. Doubling the file to 2 000 000 records adds only one more comparison.`,
    },
    {
      id: "a-computer-science-19-4",
      part: "19.2",
      paper: "P4",
      cmd: "Trace",
      marks: 6,
      stem: "This recursive function is used in a check-digit program:\n\n    FUNCTION DigitSum(N : INTEGER) RETURNS INTEGER\n        IF N < 10 THEN\n            RETURN N\n        ELSE\n            RETURN (N MOD 10) + DigitSum(N DIV 10)\n        ENDIF\n    ENDFUNCTION",
      q: "(a) Trace the call DigitSum(4729), showing each call and the value returned. [3]\n(b) Identify the base case. [1]\n(c) Rewrite DigitSum as an iterative function. [2]",
      scheme: [
        "(a) 1 mark: calls DigitSum(4729), DigitSum(472), DigitSum(47), DigitSum(4) in that order",
        "1 mark: DigitSum(4) returns 4, then 7 + 4 = 11, 2 + 11 = 13",
        "1 mark: final value 9 + 13 = 22",
        "(b) 1 mark: IF N < 10 THEN RETURN N / when N is a single digit",
        "(c) 1 mark: loop while N > 0 adding N MOD 10 to a running total",
        "1 mark: N ← N DIV 10 inside the loop and the total returned",
      ],
      model: `**(a)** Going down (each call waits for the next):

| Call | N MOD 10 | Next call |
|---|---|---|
| DigitSum(4729) | 9 | DigitSum(472) |
| DigitSum(472) | 2 | DigitSum(47) |
| DigitSum(47) | 7 | DigitSum(4) |
| DigitSum(4) | base case | returns 4 |

Coming back up (unwinding the stack): DigitSum(47) returns 7 + 4 = 11, DigitSum(472) returns 2 + 11 = 13, DigitSum(4729) returns 9 + 13 = **22**.

**(b)** The base case is **IF N < 10 THEN RETURN N**: a single digit is its own digit sum, so no further call is made.

**(c)** Thinking path: the recursion peels off the last digit (MOD 10) and passes on the rest (DIV 10). A loop can do the same with a running total.

~~~
FUNCTION DigitSumIter(N : INTEGER) RETURNS INTEGER
    DECLARE Total : INTEGER
    Total ← 0
    WHILE N > 0
        Total ← Total + (N MOD 10)   // add last digit
        N ← N DIV 10                 // remove last digit
    ENDWHILE
    RETURN Total
ENDFUNCTION
~~~

Check: 4729 gives 9, 11, 13, 22 then N = 0 so it stops. N = 0 returns 0, the same as the recursive version.`,
    },
    {
      id: "a-computer-science-19-5",
      part: "19.2",
      paper: "P4",
      cmd: "Write program code",
      marks: 8,
      stem: "A fruit stall in Port Louis keeps product names in a binary search tree stored in an array of records. -1 is the null pointer. RootPointer = 0.\n\n| Index | LeftPointer | Data | RightPointer |\n|---|---|---|---|\n| 0 | 1 | Mango | 2 |\n| 1 | 3 | Fig | 4 |\n| 2 | 5 | Papaya | -1 |\n| 3 | -1 | Banana | -1 |\n| 4 | -1 | Lychee | -1 |\n| 5 | -1 | Orange | -1 |",
      q: "(a) State the output of an in-order traversal of the tree. [1]\n(b) Write a recursive procedure, InOrder, that takes a pointer as its parameter and outputs the data in the tree using an in-order traversal. The array is called Tree, and each element has the fields LeftPointer, Data and RightPointer. [5]\n(c) Explain how the call stack is used when InOrder(RootPointer) is called. [2]",
      scheme: [
        "(a) 1 mark: Banana, Fig, Lychee, Mango, Orange, Papaya",
        "(b) 1 mark: procedure header with INTEGER pointer parameter",
        "1 mark: checks pointer is not -1 (base case: do nothing for a null pointer)",
        "1 mark: recursive call with Tree[Pointer].LeftPointer",
        "1 mark: outputs Tree[Pointer].Data after the left call",
        "1 mark: recursive call with Tree[Pointer].RightPointer after the output",
        "(c) 1 mark: each call pushes a stack frame holding the return address and the parameter (pointer) value",
        "1 mark: when a call reaches a null pointer it returns, its frame is popped and execution continues from the saved return address in the previous call",
      ],
      model: `**(a)** In-order means left subtree, node, right subtree, which for a binary search tree gives alphabetical order: **Banana, Fig, Lychee, Mango, Orange, Papaya**.

**(b) Thinking path.** In-order on any node is: do the whole left side, print me, do the whole right side. The left and right sides are smaller trees, so the procedure can call itself. The base case is a null pointer (-1): there is nothing there, so do nothing.

~~~
PROCEDURE InOrder(Pointer : INTEGER)
    IF Pointer <> -1 THEN                        // base case: -1 means empty
        CALL InOrder(Tree[Pointer].LeftPointer)  // whole left subtree
        OUTPUT Tree[Pointer].Data                // this node
        CALL InOrder(Tree[Pointer].RightPointer) // whole right subtree
    ENDIF
ENDPROCEDURE
~~~

Trace start: InOrder(0) calls InOrder(1), which calls InOrder(3), which calls InOrder(-1) (does nothing), outputs Banana, calls InOrder(-1), returns. Back in InOrder(1) it outputs Fig, then InOrder(4) outputs Lychee, and so on.

**Python** (each node as [left, data, right]):

~~~
def in_order(pointer):
    if pointer != -1:
        in_order(tree[pointer][0])
        print(tree[pointer][1])
        in_order(tree[pointer][2])
~~~

**(c)** Each time InOrder is called, a **stack frame** holding the **return address** and the value of **Pointer** is **pushed** onto the call stack, so every call remembers which node it is on. When a call meets a null pointer it ends, its frame is **popped**, and execution carries on from the saved return address in the call below, with that call's own Pointer value restored.`,
    },
  ],
  games: [
    { name: "Card Shuffle Sort", idea: "A row of playing-card swimmers' times where students physically perform insertion sort and bubble sort, with a comparison counter running.", how: "Students drag the next card left into place (insertion) or swap neighbours (bubble). The game counts comparisons and shifts and plots them against n as they replay with 5, 10 and 20 cards, so they see the O(n²) curve and how nearly sorted data makes insertion sort fast.", teaches: "19.1" },
    { name: "Recursion Elevator", idea: "Each recursive call is a floor going down in a lift; return values ride the lift back up.", how: "Students are given a recursive function (digit sum, factorial, in-order traversal). They press 'call' to go down a floor, filling in the parameter on a frame card, until they hit the base case. Then they press 'return' and must type the value carried up each floor. Missing a base case makes the lift crash through the basement (stack overflow).", teaches: "19.2" },
  ],
};

// ---------------------------------------------------------------- 20
chapters["20"] = {
  gaps: "The notes listed OOP terms and file commands but did not show inheritance with SUPER and an overridden method, a worked Prolog query with more than one answer or a recursive rule, a memory table for the addressing modes, or a complete file-reading routine that handles more than one kind of exception.",
  quick: `## Must-know definitions
- **Programming paradigm**: a style or way of approaching programming (low-level, imperative/procedural, object-oriented, declarative).
- **Encapsulation**: attributes and methods are combined in a class, and attributes are made **private** so they can only be changed through the class's methods (getters/setters).
- **Inheritance**: a **subclass (child)** takes the attributes and methods of a **superclass (parent)** and can add its own.
- **Polymorphism**: a method with the **same name** behaves differently depending on the class of the object (a subclass **overrides** the parent's method).
- **Containment (aggregation)**: a class contains objects of another class as attributes (a Ferry **has** Passengers), not "is a".
- **Declarative programming**: the programmer states **facts and rules**; the language finds answers to a **goal** (query) by matching. Prolog: constants start lowercase, variables start Uppercase.
- **Addressing modes**: **immediate** (the operand is the value), **direct** (the operand is the address of the value), **indirect** (the operand is an address that holds the address of the value), **indexed** (address = operand + index register IX), **relative** (address = current instruction address + offset).
- **Exception**: an unexpected event at **run time** that would stop the program (file not found, division by zero, wrong data type). **Exception handling** catches it and runs recovery code instead of crashing.

## Common mistakes
- Making attributes PUBLIC "so the subclass can see them". Keep them PRIVATE and use methods or SUPER.
- Confusing inheritance ("is a") with containment ("has a").
- In Prolog, writing variables in lowercase: then they are constants and the query fails.
- Saying exception handling fixes syntax errors. It deals with **run-time** errors only.

## Exam technique
- Paper 4: write the constructor first, then getters/setters, then other methods. Test every method from a main program.
- Prolog: list results in the order the facts appear in the program.
- Exceptions: say which line could fail and why, put only that code in the TRY block, and give the user a useful message.`,
  questions: [
    {
      id: "a-computer-science-20-1",
      part: "20.1",
      paper: "P4",
      cmd: "Write program code",
      marks: 10,
      stem: "Lagoon Ferries sells tickets for crossings between Mauritius and Rodrigues. Every ticket has a ticket ID and a base price in rupees. A return ticket also stores the return route and costs 1.8 times the base price.",
      q: "(a) Write program code or pseudocode for a class Ticket with private attributes TicketID and BasePrice, a constructor, and a public method GetPrice() that returns the base price. [4]\n(b) Write program code or pseudocode for a class ReturnTicket that inherits from Ticket, has a private attribute ReturnRoute, a constructor, and a method GetPrice() that returns 1.8 times the base price. [4]\n(c) Explain how your answer shows polymorphism. [2]",
      scheme: [
        "(a) 1 mark: class declaration with PRIVATE TicketID : STRING and BasePrice : REAL",
        "1 mark: constructor taking two parameters",
        "1 mark: constructor assigns parameters to the attributes",
        "1 mark: public GetPrice method returning BasePrice",
        "(b) 1 mark: ReturnTicket INHERITS Ticket and PRIVATE ReturnRoute",
        "1 mark: constructor with three parameters",
        "1 mark: calls the parent constructor (SUPER.NEW / super().__init__) and sets ReturnRoute",
        "1 mark: GetPrice overridden, returning 1.8 * parent's GetPrice (not accessing the private attribute directly)",
        "(c) 1 mark: the method GetPrice has the same name in both classes but is redefined/overridden in ReturnTicket",
        "1 mark: the version run depends on the class of the object, e.g. a Ticket returns the base price, a ReturnTicket returns 1.8 times it",
      ],
      model: `**Understand.** Two kinds of ticket share an ID and base price, and only the price rule and the extra route differ. That is "a return ticket **is a** ticket", so inheritance fits.

**Decompose.** Parent: private attributes, constructor, getter. Child: extra private attribute, constructor that reuses the parent's constructor, and its own GetPrice.

~~~
CLASS Ticket
    PRIVATE TicketID : STRING
    PRIVATE BasePrice : REAL

    PUBLIC PROCEDURE NEW(GivenID : STRING, GivenPrice : REAL)
        TicketID ← GivenID
        BasePrice ← GivenPrice
    ENDPROCEDURE

    PUBLIC FUNCTION GetPrice() RETURNS REAL
        RETURN BasePrice
    ENDFUNCTION
ENDCLASS

CLASS ReturnTicket INHERITS Ticket
    PRIVATE ReturnRoute : STRING

    PUBLIC PROCEDURE NEW(GivenID : STRING, GivenPrice : REAL, GivenRoute : STRING)
        SUPER.NEW(GivenID, GivenPrice)     // parent sets ID and price
        ReturnRoute ← GivenRoute
    ENDPROCEDURE

    PUBLIC FUNCTION GetPrice() RETURNS REAL  // overrides the parent
        RETURN SUPER.GetPrice() * 1.8
    ENDFUNCTION
ENDCLASS
~~~

BasePrice is private to Ticket, so ReturnTicket gets it through **SUPER.GetPrice()** instead of reading it directly. That keeps the encapsulation.

**Python:**

~~~
class Ticket:
    def __init__(self, ticket_id, base_price):
        self.__ticket_id = ticket_id
        self.__base_price = base_price

    def get_price(self):
        return self.__base_price

class ReturnTicket(Ticket):
    def __init__(self, ticket_id, base_price, return_route):
        super().__init__(ticket_id, base_price)
        self.__return_route = return_route

    def get_price(self):
        return super().get_price() * 1.8

single = Ticket("LF101", 4000.0)
ret = ReturnTicket("LF102", 4000.0, "Port Mathurin to Port Louis")
print(single.get_price(), ret.get_price())   # 4000.0 7200.0
~~~

**(c)** **GetPrice** has the **same name** in both classes but ReturnTicket **overrides** it. When GetPrice is called, the version that runs depends on the **class of the object**: the Ticket object returns 4000, the ReturnTicket object returns 7200. That is polymorphism.`,
    },
    {
      id: "a-computer-science-20-2",
      part: "20.1",
      paper: "P3",
      cmd: "State",
      marks: 7,
      stem: "A declarative program stores bus routes:\n\n    01 route(port_louis, moka).\n    02 route(moka, flacq).\n    03 route(port_louis, quatre_bornes).\n    04 route(quatre_bornes, curepipe).\n    05 route(curepipe, mahebourg).\n    06 twostops(X, Z) :- route(X, Y), route(Y, Z).",
      q: "(a) State the result(s) returned by the goal route(port_louis, Where). [2]\n(b) State the result(s) returned by the goal twostops(port_louis, Z). [2]\n(c) Write a recursive rule, reachable(X, Y), that is true if Y can be reached from X using one or more routes. [3]",
      scheme: [
        "(a) 1 mark: Where = moka",
        "1 mark: Where = quatre_bornes (both, in this order)",
        "(b) 1 mark: Z = flacq",
        "1 mark: Z = curepipe",
        "(c) 1 mark: base clause reachable(X, Y) :- route(X, Y).",
        "1 mark: recursive clause using route(X, Z) ...",
        "1 mark: ... followed by reachable(Z, Y)",
        "Accept IF for :- and AND for the comma",
      ],
      model: `Thinking path: a goal is matched against the clauses from the top. Uppercase names (Where, Z) are variables that Prolog fills in; lowercase names are constants.

**(a)** Clauses 01 and 03 match route(port_louis, ...):
Where = **moka**; Where = **quatre_bornes**

**(b)** Rule 06 needs route(port_louis, Y) then route(Y, Z).
- Y = moka, then route(moka, Z) gives Z = **flacq**
- Y = quatre_bornes, then route(quatre_bornes, Z) gives Z = **curepipe**

**(c)** Like any recursion it needs a base case (one direct route) and a general case (one route, then keep going):

    reachable(X, Y) :- route(X, Y).
    reachable(X, Y) :- route(X, Z), reachable(Z, Y).

For example reachable(port_louis, mahebourg) is true: port_louis to quatre_bornes, then quatre_bornes to curepipe, then curepipe to mahebourg.
(Some papers write :- as IF and the comma as AND; the meaning is the same.)`,
    },
    {
      id: "a-computer-science-20-3",
      part: "20.1",
      paper: "P3",
      cmd: "State",
      marks: 5,
      stem: "Some memory locations hold these values. The index register (IX) contains 3.\n\n| Address | Contents |\n|---|---|\n| 30 | 45 |\n| 31 | 12 |\n| 33 | 99 |\n| 45 | 7 |",
      q: "(a) State the value loaded into the accumulator by each instruction:\n    (i) LDM #30  (ii) LDD 30  (iii) LDI 30  (iv) LDX 30 [4]\n(b) Describe relative addressing. [1]",
      scheme: [
        "(a)(i) 1 mark: 30 (immediate)",
        "(ii) 1 mark: 45 (direct: contents of address 30)",
        "(iii) 1 mark: 7 (indirect: address 30 holds 45, contents of 45)",
        "(iv) 1 mark: 99 (indexed: address 30 + 3 = 33)",
        "(b) 1 mark: the address used is the current instruction's address (program counter) plus an offset given in the instruction",
      ],
      model: `**(a)**
- (i) **LDM #30**, immediate: the operand itself is loaded, so ACC = **30**.
- (ii) **LDD 30**, direct: load the contents of address 30, so ACC = **45**.
- (iii) **LDI 30**, indirect: address 30 holds 45, which is the address to use; address 45 holds 7, so ACC = **7**.
- (iv) **LDX 30**, indexed: address = 30 + IX = 30 + 3 = 33, which holds 99, so ACC = **99**.

**(b)** **Relative addressing**: the operand is an **offset**, and the address used is the **current instruction's address plus that offset**, so the code still works wherever it is loaded in memory.`,
    },
    {
      id: "a-computer-science-20-4",
      part: "20.2",
      paper: "P4",
      cmd: "Write program code",
      marks: 8,
      stem: "A teacher at a college in Moka saves test scores in a text file, Scores.txt, one whole number per line. Some lines were typed wrongly and contain text such as 'abs'.",
      q: "Write program code for a function, AverageScore, that:\n- opens Scores.txt and reads every line\n- ignores any line that is not a whole number, and counts how many were ignored\n- outputs how many lines were ignored\n- returns the average of the valid scores\nThe function must use exception handling so the program does not crash if the file is missing or contains no valid scores. In these cases it outputs a suitable message and returns -1.",
      scheme: [
        "1 mark: opens the file for reading inside a try / exception block",
        "1 mark: loop that reads each line until end of file",
        "1 mark: converts each line to an integer inside its own try block",
        "1 mark: adds valid scores to a total and counts them",
        "1 mark: catches the conversion error (e.g. ValueError) and increments an ignored counter",
        "1 mark: catches file not found, outputs a message and returns -1",
        "1 mark: handles no valid scores (count = 0 / division by zero), outputs a message and returns -1",
        "1 mark: closes the file, outputs the ignored count and returns total / count",
      ],
      model: `**Step 1, understand.** Input: lines of text. Output: number ignored, and the average. Things that can go wrong at **run time**: the file does not exist, a line is not a number, every line is bad (dividing by zero).

**Step 2, decompose.** (1) open the file, protected; (2) loop over lines; (3) convert each line, protected, so one bad line does not stop the loop; (4) count good and bad; (5) check there is at least one good score before dividing.

**Step 3, pseudocode outline** (file part):

~~~
OPENFILE "Scores.txt" FOR READ
WHILE NOT EOF("Scores.txt")
    READFILE "Scores.txt", Line
    // try to convert Line to INTEGER, add to Total, Count ← Count + 1
    // if conversion fails, Ignored ← Ignored + 1
ENDWHILE
CLOSEFILE "Scores.txt"
~~~

**Step 4, Python:**

~~~
def average_score():
    total = 0
    count = 0
    ignored = 0
    try:
        with open("Scores.txt", "r") as file:   # closes the file automatically
            for line in file:
                try:
                    total += int(line.strip())
                    count += 1
                except ValueError:              # e.g. "abs"
                    ignored += 1
    except FileNotFoundError:
        print("Scores.txt could not be found")
        return -1

    print("Lines ignored:", ignored)
    if count == 0:
        print("No valid scores in the file")
        return -1
    return total / count
~~~

**Test plan.** Normal: file with 50, 70, 90 returns 70.0, ignored 0. Invalid: 50, abs, 70 returns 60.0, ignored 1. Extreme: all lines invalid returns -1 with a message. File renamed: returns -1 with the 'could not be found' message.`,
    },
    {
      id: "a-computer-science-20-5",
      part: "20.2",
      paper: "P4",
      cmd: "Write pseudocode",
      marks: 6,
      stem: "Curepipe Gym stores member records in a random file, Members.dat. Each record is of type TMember, with fields Name : STRING and Points : INTEGER. A member's record is stored at the position equal to their member number.",
      q: "(a) Write a pseudocode procedure, AddPoints, that takes a member number and a number of extra points as parameters, reads that member's record, adds the points and writes the updated record back to the same position. [5]\n(b) Explain why random access is better than serial access for this task. [1]",
      scheme: [
        "(a) 1 mark: procedure header with two INTEGER parameters and a local variable of type TMember",
        "1 mark: OPENFILE \"Members.dat\" FOR RANDOM",
        "1 mark: SEEK to the member number then GETRECORD into the variable",
        "1 mark: adds the extra points to the Points field",
        "1 mark: SEEK to the same position, PUTRECORD and CLOSEFILE",
        "(b) 1 mark: it goes straight to the one record needed without reading all earlier records / faster for updating a single record",
      ],
      model: `**Thinking path.** Random file means I can jump to a position with SEEK. To update one record I must: read it, change it in memory, then write it back **to the same place**. I SEEK again before writing so the record is not written in the next position.

**(a)**

~~~
PROCEDURE AddPoints(MemberNumber : INTEGER, ExtraPoints : INTEGER)
    DECLARE ThisMember : TMember
    OPENFILE "Members.dat" FOR RANDOM
    SEEK "Members.dat", MemberNumber
    GETRECORD "Members.dat", ThisMember          // read the record
    ThisMember.Points ← ThisMember.Points + ExtraPoints
    SEEK "Members.dat", MemberNumber             // back to the same position
    PUTRECORD "Members.dat", ThisMember          // overwrite it
    CLOSEFILE "Members.dat"
ENDPROCEDURE
~~~

**(b)** With random access the program **goes straight to the member's record** using its position, instead of reading every record before it as serial access would, so the update is much faster for a large file.`,
    },
  ],
  games: [
    { name: "Class Family Tree", idea: "Students build an inheritance tree of Mauritian vehicles (Vehicle, Bus, Taxi, Ferry) and watch method calls travel up the tree until they find a definition.", how: "Each class card holds attributes and methods. Students drag methods into parent or child classes and mark them private or public. Then a 'call' token (for example GetFare on a Taxi object) is dropped in: it lights up the overriding method or climbs to the parent's. Breaking encapsulation (a child touching a private attribute) is rejected with an explanation.", teaches: "20.1" },
    { name: "Exception Escape Room", idea: "A program walks through rooms reading files and numbers, and hidden traps (missing file, bad text, zero) try to crash it.", how: "Students place try/except 'safety nets' only around the lines that can fail and choose the right exception type for each trap. Nets in the wrong place or the wrong type let the program crash; nets around everything cost points for hiding bugs. A second level adds random-file rooms where they must SEEK to the right record number before reading.", teaches: "20.2" },
  ],
};

export default { course: "a-computer-science", style: "computer-science", chapters };
