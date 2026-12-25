# Answer scheme
**O Level Computer Science (2210) · Chapter 3: Hardware**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Describe [4 marks]
*P1 style, syllabus 3.1*

Describe the fetch stage of the fetch-decode-execute cycle in a von Neumann computer. Refer to the registers and buses used.

**Mark points**

- 1 mark: the program counter (PC) holds the address of the next instruction
- 1 mark: this address is copied into the memory address register (MAR)
- 1 mark: the address is sent along the address bus to memory
- 1 mark: the instruction at that address is sent along the data bus to the memory data register (MDR)
- 1 mark: the instruction is copied from the MDR into the current instruction register (CIR)
- 1 mark: the PC is incremented (by 1) so it points to the next instruction
- Max 4

**Model answer**

- The **PC** holds the **address** of the next instruction. This address is copied into the **MAR**.
- The address is sent along the **address bus** to memory (RAM).
- The **instruction** stored at that address is sent back along the **data bus** into the **MDR**.
- The instruction is copied from the MDR into the **CIR**, ready to be decoded.
- The **PC is incremented** so it holds the address of the next instruction.

## 2. Explain [6 marks]
*P1 style, syllabus 3.1*

> Ritesh edits videos and plays games. He is choosing between two laptops.
> Laptop A: 4 cores, clock speed 3.4 GHz, cache 8 MiB
> Laptop B: 8 cores, clock speed 2.8 GHz, cache 16 MiB

Explain how the number of cores, the clock speed and the cache size each affect the performance of the CPU, and explain which laptop is likely to perform better for Ritesh.

**Mark points**

- 1 mark: clock speed is the number of FDE cycles per second
- 1 mark: a higher clock speed means more instructions can be processed per second (Laptop A is faster per core)
- 1 mark: each core can process instructions independently / at the same time
- 1 mark: more cores only help if the software can split tasks across cores
- 1 mark: cache is very fast memory close to the CPU that stores frequently used instructions and data
- 1 mark: a larger cache means fewer slower fetches from RAM (Laptop B)
- 1 mark: justified choice, e.g. Laptop B, because video editing software can use many cores and it has a larger cache, even though its clock speed is lower
- Max 6. Choice mark only with a reason

**Model answer**

- **Clock speed** is the number of fetch-decode-execute cycles per second. A higher clock speed means **more instructions per second**, so each core of **Laptop A** (3.4 GHz) works faster.
- Each **core** can process instructions **at the same time** as the others. Laptop B has 8 cores, so it can do more at once, **but only if the software can split its work** between cores.
- **Cache** is very fast memory close to the CPU that holds frequently used instructions and data. A **larger cache** (Laptop B, 16 MiB) means the CPU has to fetch from slower RAM less often.
- **Choice**: Laptop B is likely to be better for Ritesh. Video editing software usually spreads its work across many cores, and the bigger cache helps too. Laptop A's higher clock speed only wins on tasks that use few cores.

## 3. Explain [4 marks]
*P1 style, syllabus 3.3*

> Leena is a university student who carries her laptop on the bus every day. She is choosing between a magnetic hard disk drive (HDD) and a solid-state drive (SSD).

Explain why an SSD is more suitable than an HDD for Leena's laptop.

**Mark points**

- 1 mark: an SSD has no moving parts
- 1 mark: so it is more durable / less likely to be damaged if the laptop is knocked or dropped on the bus
- 1 mark: faster access to data / the laptop starts up and loads files faster
- 1 mark: uses less power, so the battery lasts longer
- 1 mark: lighter / smaller, so the laptop is easier to carry
- 1 mark: silent / produces less heat
- Max 4. Points must be about the SSD being better, not a list of features

**Model answer**

- An SSD has **no moving parts**, so it is **more durable**: it is less likely to be damaged when the laptop is knocked about on the bus.
- It has **faster access** to data, so the laptop boots and opens files quicker.
- It uses **less power**, so Leena's battery lasts longer between charges.
- It is **lighter and smaller**, which matters for a laptop carried every day.

## 4. Describe [4 marks]
*P1 style, syllabus 3.2*

> A supermarket in Phoenix uses barcode scanners at its checkouts.

Describe how a barcode scanner is used to read a barcode and find the price of a product.

**Mark points**

- 1 mark: the scanner shines a laser / light onto the barcode
- 1 mark: the white spaces reflect more light than the black bars
- 1 mark: a sensor detects the pattern of reflected light
- 1 mark: the pattern is converted into a digital (binary) code / the product number
- 1 mark: the number is sent to the computer, which searches the product database / file for the matching record
- 1 mark: the price (and name) is returned and shown on the checkout screen
- Max 4

**Model answer**

- The scanner shines a **laser (light)** across the barcode.
- The **white spaces reflect more light** than the **black bars**, and a **sensor** detects the pattern of reflected light.
- The pattern is **converted into a digital code**: the product's number.
- The computer **searches the product database** for that number and returns the **price**, which is shown on the checkout screen.

## 5. State / Describe [5 marks]
*P1 style, syllabus 3.4*

> The Rajcoomar family has a home network with two phones, a laptop and a smart TV, all connected to a router.

(a) State two differences between a MAC address and an IP address. [2]
(b) Describe the role of the router in this home network. [3]

**Mark points**

- (a) 1 mark per difference, max 2:
- MAC address is set by the manufacturer / fixed, IP address is assigned by the network and can change (dynamic)
- MAC address identifies the device's NIC / physical address, IP address identifies the device's location on a network / logical address
- MAC address is 48 bits (shown in hex); IPv4 address is 32 bits, IPv6 is 128 bits
- (b) 1 mark: connects the home network to the internet / to other networks
- (b) 1 mark: receives packets and forwards them towards their destination using the IP address
- (b) 1 mark: sends incoming packets to the correct device on the home network
- (b) 1 mark: assigns (dynamic) IP addresses to devices on the home network
- (b) Max 3

**Model answer**

**(a)**

- A **MAC address** is **set by the manufacturer** and does not change; an **IP address** is **assigned by the network** and can change.
- A MAC address is **48 bits**; an IPv4 address is **32 bits** (IPv6 is 128 bits).

**(b)**

- The router **connects the home network to the internet** (another network).
- It reads the **destination IP address** on each packet and **forwards** it towards its destination.
- It sends incoming packets to the **correct device**, for example the video stream to the smart TV, and it **assigns IP addresses** to the phones, laptop and TV.
