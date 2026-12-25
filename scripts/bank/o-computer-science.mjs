// O Level Computer Science 2210 question bank. Fresh questions written in Cambridge style (original, not taken from or copied from past papers).

// Shared stem for the chapter 9 (databases) questions.
const MEDICINE_TABLE = `A pharmacy in Curepipe stores data about its medicines in a database table called MEDICINE.

| MedID | MedName | Category | Price | StockLevel | NeedsPrescription |
|---|---|---|---|---|---|
| M001 | Paracetamol 500mg | Pain | 45.00 | 120 | FALSE |
| M002 | Amoxicillin 250mg | Antibiotic | 180.50 | 35 | TRUE |
| M003 | Cetirizine 10mg | Allergy | 95.00 | 60 | FALSE |
| M004 | Ibuprofen 400mg | Pain | 75.00 | 15 | FALSE |
| M005 | Salbutamol inhaler | Asthma | 260.00 | 8 | TRUE |
| M006 | Loratadine 10mg | Allergy | 110.00 | 0 | FALSE |
| M007 | Omeprazole 20mg | Stomach | 150.00 | 42 | TRUE |`;

export default {
  course: "o-computer-science",
  style: "computer-science",
  chapters: {
    "1": {
      gaps: "The notes never give the uses of hexadecimal the syllabus lists, the two's complement range, a definition of overflow, the sound file size formula, or what happens to the bits lost in a shift.",
      quick: `**Must-know definitions**
- **Overflow**: the result of a calculation is too large to fit in the number of bits available (for 8 bits, anything over 255).
- **8-bit two's complement range**: -128 to +127. The most significant bit (MSB) is worth -128.
- **Character set**: all the characters a computer can represent, each with its own unique binary code.
- **Hexadecimal uses**: HTML colour codes, MAC addresses, IPv6 addresses, error codes. Hex is used because it is shorter and easier for humans to read than binary, so fewer mistakes are made.
- **Sound file size (bits)** = sample rate × sample resolution × length in seconds.

**Common mistakes**
- Saying "hex uses less memory". It does not: the computer still stores binary. Hex only helps **humans**.
- Mixing kB (1000 bytes) and KiB (1024 bytes). Use the unit in the question.
- Forgetting that a logical shift fills empty places with **0**, and that bits shifted off the end are **lost**, so a right shift can lose accuracy (odd numbers).
- Writing "lossy makes it blurry". Say data is **permanently removed** and the original cannot be restored.

**Exam technique**
- File size questions: formula, substitute, ÷ 8 for bytes, ÷ 1024 for each step up. Show every line: method marks exist.
- "Explain why the answer is wrong" after an addition: name **overflow** and say the 9th bit cannot be stored.`,
      questions: [
        {
          id: "o-computer-science-1-1",
          part: "1.1",
          paper: "P1",
          cmd: "Convert",
          marks: 2,
          stem: null,
          q: "Convert the denary number 179 into:\n(a) an 8-bit binary number [1]\n(b) a hexadecimal number [1]",
          scheme: [
            "1 mark: (a) 10110011",
            "1 mark: (b) B3",
            "Follow through: award (b) if it is the correct hex for an incorrect answer to (a)",
          ],
          model: `**(a)** Use the place values and take away the biggest that fits each time.

| 128 | 64 | 32 | 16 | 8 | 4 | 2 | 1 |
|---|---|---|---|---|---|---|---|
| 1 | 0 | 1 | 1 | 0 | 0 | 1 | 1 |

179 - 128 = 51, 51 - 32 = 19, 19 - 16 = 3, 3 - 2 = 1, 1 - 1 = 0.
Answer: **10110011**

**(b)** Split into nibbles: 1011 | 0011. 1011 = 8 + 2 + 1 = 11 = B, 0011 = 3.
Answer: **B3** (check: 11 × 16 + 3 = 179).`,
        },
        {
          id: "o-computer-science-1-2",
          part: "1.1",
          paper: "P1",
          cmd: "Add / Explain",
          marks: 4,
          stem: null,
          q: "(a) Add the binary numbers 10011101 and 01110110. Give your answer as an 8-bit binary number. [2]\n(b) Explain why the 8-bit answer you gave in (a) is not correct. [2]",
          scheme: [
            "(a) 1 mark: 00010011",
            "(a) 1 mark: carry shown out of the most significant bit / 9th bit identified as 1",
            "(b) 1 mark: an overflow error has occurred",
            "(b) 1 mark: the correct result (275) is greater than 255 / the largest value that can be stored in 8 bits",
            "(b) 1 mark: the 9th bit / final carry cannot be stored so it is lost",
            "(b) Max 2",
          ],
          model: `**(a)** Add from the right, carrying 1 when the column makes 2 or 3.

~~~
            1 0 0 1 1 1 0 1
          + 0 1 1 1 0 1 1 0
  carry   1 1 1 1 1 1
          -----------------
          1 0 0 0 1 0 0 1 1
~~~

(Carries are made in the 3rd column from the right and every column after it.)

The 8-bit answer is **00010011**, with a 1 carried out of the 8th column.

**(b)** This is an **overflow** error. 10011101 is 157 and 01110110 is 118, so the real total is 275. The largest number 8 bits can hold is **255**, so the 9th bit (the final carry) cannot be stored and is lost. The register is left holding 19, which is wrong.`,
        },
        {
          id: "o-computer-science-1-3",
          part: "1.1",
          paper: "P1",
          cmd: "Give / Explain",
          marks: 4,
          stem: "An 8-bit register holds the binary number 00101110.",
          q: "(a) Give the 8-bit two's complement representation of the denary number -46. [1]\n(b) Show the contents of the register after a logical right shift of 3 places. [1]\n(c) Explain the effect of this shift on the value stored. [2]",
          scheme: [
            "(a) 1 mark: 11010010",
            "(b) 1 mark: 00000101",
            "(c) 1 mark: each right shift divides by 2, so 3 places divides by 8",
            "(c) 1 mark: the value becomes 5 not 5.75 / 46 ÷ 8 is not exact",
            "(c) 1 mark: because the 1s shifted off the right-hand end are lost, accuracy is lost",
            "(c) Max 2",
          ],
          model: `**(a)** 00101110 is +46 (32 + 8 + 4 + 2). Flip every bit: 11010001. Add 1: **11010010**.
Check: -128 + 64 + 16 + 2 = -46.

**(b)** Every bit moves 3 places right, 0s fill the left, and 110 falls off the right: **00000101**.

**(c)** Each right shift halves the number, so 3 shifts divide by 2 × 2 × 2 = 8. 46 ÷ 8 = 5.75, but the register now holds 5, because the bits shifted off the right-hand end are **lost**. So the result is **not accurate**.`,
        },
        {
          id: "o-computer-science-1-4",
          part: "1.2",
          paper: "P1",
          cmd: "Calculate / Explain",
          marks: 4,
          stem: "Radio Plus in Port Louis records a 20-second mono advert. The sample rate is 8000 samples per second and the sample resolution is 16 bits.",
          q: "(a) Calculate the file size of the advert in kibibytes (KiB). Show your working. [2]\n(b) The station increases the sample rate. Explain two effects of this. [2]",
          scheme: [
            "(a) 1 mark: correct working, 8000 × 16 × 20 (= 2 560 000 bits) ÷ 8 ÷ 1024",
            "(a) 1 mark: 312.5 KiB",
            "(b) 1 mark: the file size increases (more samples are stored each second)",
            "(b) 1 mark: the recording is more accurate / closer to the original sound / better quality",
            "(b) 1 mark: takes longer to download or stream / uses more bandwidth",
            "(b) Max 2",
          ],
          model: `**(a)** Formula first: size in bits = sample rate × resolution × seconds.
- 8000 × 16 × 20 = 2 560 000 bits
- ÷ 8 = 320 000 bytes
- ÷ 1024 = **312.5 KiB**

**(b)** A higher sample rate means more samples are taken each second.
- The sound is captured **more accurately**, so it is closer to the original sound (better quality).
- More samples must be stored, so the **file size increases** and it takes longer to download or stream.`,
        },
        {
          id: "o-computer-science-1-5",
          part: "1.3",
          paper: "P1",
          cmd: "Explain",
          marks: 6,
          stem: "Anaïs runs a cake shop in Curepipe. Her website shows large photos of her cakes and lets customers download a text file of her price list. One simple banner image has a row of pixels stored as: W W W W W W B B B W W W W (W = white, B = black).",
          q: "(a) Show how run-length encoding (RLE) would store this row of pixels and explain why RLE is a lossless method. [3]\n(b) Explain why Anaïs should use lossy compression for the cake photos but lossless compression for the price list. [3]",
          scheme: [
            "(a) 1 mark: 6W 3B 4W (or equivalent such as 6 W 3 B 4 W)",
            "(a) 1 mark: RLE stores each run of identical data as one copy of the value and a count",
            "(a) 1 mark: no data is removed so the original can be restored exactly",
            "(b) 1 mark: lossy removes data permanently, e.g. detail the eye is unlikely to notice / reduces colour depth or resolution",
            "(b) 1 mark: so the photo files are much smaller and load faster on the website",
            "(b) 1 mark: the text file must be restored exactly / any lost character would change prices or words, so lossless is needed",
            "Max 3 for each part",
          ],
          model: `**(a)** RLE replaces each **run** of identical values with a **count and one copy of the value**:
**6W 3B 4W**.
It is lossless because **no data is removed**: decoding "6W" gives back exactly six whites, so the **original can be restored exactly**.

**(b)**
- Photos: lossy compression **permanently removes** data the human eye is unlikely to notice (for example very similar colours or fine detail). This makes the files **much smaller**, so the cake photos load faster for customers.
- Price list: a text file must come back **exactly the same**. If lossy removed even one character, a price such as Rs 450 could become wrong, so **lossless** compression must be used.`,
        },
      ],
      games: [
        {
          name: "Nibble Vault",
          idea: "A bank vault door with 8 bit switches and a hex keypad. The door shows a denary target, students must flip the right bits, then type the hex code to open it.",
          how: "Each round gives a denary number (later rounds give hex or a negative number for two's complement). Flipping a switch shows the running total live. Bonus round: two numbers are added and an 'overflow alarm' goes off if the carry leaves the 8th bit; players must press the alarm button to score.",
          teaches: "1.1",
        },
        {
          name: "Pixel Budget",
          idea: "Students design a small game sprite but must keep it under a file size budget set by the 'game studio'.",
          how: "Sliders set width, height and colour depth; a meter shows the size in bits, bytes and KiB using the formula. Each level lowers the budget. A second mode does the same with a sound clip (sample rate, resolution, seconds), and a 'compress' button lets them choose RLE or lossy and see what is lost.",
          teaches: "1.2, 1.3",
        },
      ],
    },
    "2": {
      gaps: "The notes never define skew or interference, never compare packet switching benefits and drawbacks, never explain how a checksum or check digit is actually used, and say nothing about positive and negative acknowledgements in ARQ.",
      quick: `**Must-know definitions**
- **Skew**: in parallel transmission the bits travel down different wires and arrive at slightly different times, so the data can be corrupted. Worse over longer distances.
- **Interference**: outside signals (electrical or magnetic) that corrupt the data while it travels. It is the main cause of transmission errors.
- **Checksum**: the sender calculates a value from the block of data and sends it with the data; the receiver does the **same calculation** and compares. Different values = error, so the data is requested again.
- **ARQ**: uses **acknowledgements** (positive or negative) and a **timeout**. No acknowledgement before the timeout = the packet is resent.
- **Check digit**: an extra digit calculated from the other digits and added to the end of a number (barcodes, ISBNs). It detects data **entry** errors such as a wrong digit or two digits swapped.

**Common mistakes**
- Saying encryption **stops** data being intercepted. It does not: it makes intercepted data **meaningless** without the key.
- Saying an echo check proves the data is correct. The error might have happened on the way **back**.
- Mixing up a check digit (data entry) with parity and checksum (transmission).
- Saying a parity check always finds errors. Two flipped bits keep the parity the same, so it is missed.

**Exam technique**
- "Justify serial" answers: name the distance, mention skew and the cost of fewer wires.
- Packet switching: benefits are no single route needed and busy routes can be avoided; drawbacks are packets arriving **out of order** and needing to be reassembled.`,
      questions: [
        {
          id: "o-computer-science-2-1",
          part: "2.1",
          paper: "P1",
          cmd: "Identify / Explain",
          marks: 4,
          stem: "A computer at Sir Seewoosagur Ramgoolam airport sends flight information to a display screen 80 metres away. Data only ever travels from the computer to the screen.",
          q: "(a) Identify the direction of data transmission being used. [1]\n(b) Explain why serial transmission is more suitable than parallel transmission for this connection. [3]",
          scheme: [
            "(a) 1 mark: simplex",
            "(b) 1 mark: serial sends data one bit at a time down a single wire",
            "(b) 1 mark: so bits arrive in the order they were sent / there is no skew",
            "(b) 1 mark: parallel suffers from skew over long distances such as 80 m, which corrupts data",
            "(b) 1 mark: serial needs fewer wires so the cable is cheaper over a long distance",
            "(b) Max 3",
          ],
          model: `**(a)** **Simplex** (one direction only).

**(b)**
- Serial sends data **one bit at a time** along a **single wire**, so the bits arrive in the same order they were sent and there is **no skew**.
- Parallel sends several bits at once on several wires. Over **80 metres** the bits arrive at slightly different times (**skew**), so the data could be corrupted.
- Serial also needs **fewer wires**, so an 80 m cable is **cheaper**.`,
        },
        {
          id: "o-computer-science-2-2",
          part: "2.1",
          paper: "P1",
          cmd: "Describe",
          marks: 5,
          stem: "Kevin sends a large video file from his laptop in Flacq to his cousin in Mumbai over the internet. Packet switching is used.",
          q: "Describe how packet switching is used to send the file.",
          scheme: [
            "1 mark: the file is broken down into packets",
            "1 mark: each packet has a header containing the destination (and source) IP address",
            "1 mark: each packet has a packet number / sequence number",
            "1 mark: each packet is sent independently / may take a different route",
            "1 mark: routers decide the route for each packet / forward packets towards the destination",
            "1 mark: packets may arrive out of order",
            "1 mark: packets are reassembled into the correct order using the packet numbers",
            "1 mark: a missing or corrupted packet is requested again",
            "Max 5",
          ],
          model: `- The video file is **broken down into packets**.
- Each packet has a **header** holding the **destination IP address**, the source IP address and a **packet number**.
- Each packet is sent **independently**, so packets can take **different routes** across the internet.
- At each **router**, the router reads the destination address and sends the packet on along the best available route.
- Packets can therefore **arrive out of order**. Kevin's cousin's computer uses the **packet numbers to reassemble** the file in the right order.
- If a packet is missing, it is **requested again** (resent).`,
        },
        {
          id: "o-computer-science-2-3",
          part: "2.2",
          paper: "P1",
          cmd: "Identify / Explain",
          marks: 3,
          stem: "Four bytes are received. The system uses even parity.\nByte A: 10110010\nByte B: 01101101\nByte C: 11100001\nByte D: 00000110",
          q: "(a) Identify the byte that has been received with an error and explain how you know. [2]\n(b) State one limitation of a parity check. [1]",
          scheme: [
            "(a) 1 mark: Byte B",
            "(a) 1 mark: it has an odd number of 1s (five) but even parity needs an even number",
            "(b) 1 mark: if two bits (an even number of bits) are flipped the parity is still correct so the error is not detected",
            "(b) 1 mark: it cannot show which bit is wrong (unless a parity block is used)",
            "(b) Max 1",
          ],
          model: `Count the 1s in each byte: A = 4, B = 5, C = 4, D = 2.

**(a)** **Byte B** has an error. It has **five** 1s, an **odd** number, but the system uses **even parity**, so every byte should have an even number of 1s.

**(b)** If **two bits** are changed, the number of 1s stays even, so the error is **not detected**.`,
        },
        {
          id: "o-computer-science-2-4",
          part: "2.2",
          paper: "P1",
          cmd: "Explain",
          marks: 4,
          stem: null,
          q: "Explain how an automatic repeat request (ARQ) is used to make sure data is received correctly.",
          scheme: [
            "1 mark: the receiver checks the data for errors (e.g. using a check such as a checksum)",
            "1 mark: if correct, the receiver sends a positive acknowledgement back to the sender",
            "1 mark: if an error is found, the receiver sends a negative acknowledgement / requests the data again",
            "1 mark: the sender starts a timer (timeout) when it sends the data",
            "1 mark: if no acknowledgement is received before the timeout, the data is sent again",
            "1 mark: this repeats until a positive acknowledgement is received (or a set number of attempts)",
            "Max 4",
          ],
          model: `- When the sender sends a packet it starts a **timer** (the **timeout**).
- The receiver **checks the data for errors**.
- If the data is correct it sends a **positive acknowledgement**. If there is an error it sends a **negative acknowledgement**, asking for the data again.
- If the sender gets **no acknowledgement before the timeout**, it assumes the data was lost and **resends** it.
- This repeats until a positive acknowledgement arrives.`,
        },
        {
          id: "o-computer-science-2-5",
          part: "2.3",
          paper: "P1",
          cmd: "Explain",
          marks: 6,
          stem: "Island Gadgets is an online shop in Mauritius. Customers type their card details into the shop's website, and the details are sent over the internet to the shop's server.",
          q: "Explain how symmetric and asymmetric encryption work, and why asymmetric encryption is more suitable for sending the customers' card details.",
          scheme: [
            "1 mark: encryption uses an algorithm and a key to turn plaintext into ciphertext",
            "1 mark: intercepted ciphertext cannot be understood without the key",
            "1 mark: symmetric encryption uses the same key to encrypt and decrypt",
            "1 mark: so the key must be shared / sent, and could be intercepted",
            "1 mark: asymmetric uses a matching pair of keys: a public key and a private key",
            "1 mark: the shop's public key is available to anyone and is used to encrypt the card details",
            "1 mark: only the shop's private key can decrypt them, and it is never sent / kept secret",
            "1 mark: so even if the data and the public key are intercepted, the card details cannot be read",
            "Max 6",
          ],
          model: `- **Encryption** uses an algorithm and a **key** to turn **plaintext** into **ciphertext**. If ciphertext is intercepted it is **meaningless** without the key.
- **Symmetric**: the **same key** is used to encrypt and decrypt. The problem is that the key has to be **shared** with the shop, and if it is intercepted on the way, anyone can decrypt the card details.
- **Asymmetric**: uses a matching **pair** of keys. Island Gadgets publishes its **public key**, and the customer's browser uses it to **encrypt** the card details.
- Only Island Gadgets' **private key** can **decrypt** them, and the private key is **never sent** anywhere.
- So asymmetric is more suitable: even if a hacker intercepts the data **and** the public key, they still cannot read the card details.`,
        },
      ],
      games: [
        {
          name: "Packet Post Office",
          idea: "A message is cut into numbered postcards that travel across a map of routers from Flacq to Mumbai, with some routes blocked at random.",
          how: "Each player is a router with three exits. They read the destination IP on each card and pass it on; blocked routes force detours, so cards arrive jumbled. The receiver must rebuild the message by packet number and ask for any missing number to be resent. Scoring rewards a correctly reassembled message, not speed.",
          teaches: "2.1",
        },
        {
          name: "Noise Gremlin",
          idea: "A gremlin flips bits in bytes as they travel. Students choose which error check to attach before sending and see whether the gremlin gets caught.",
          how: "Each round the gremlin flips 0, 1 or 2 bits. Players pick parity, a parity block, a checksum or an echo check, then predict whether the error will be detected and located. Two flipped bits beat simple parity, so players learn the limits of each method. Final round adds an ARQ timer that resends packets with no acknowledgement.",
          teaches: "2.2",
        },
      ],
    },
    "3": {
      gaps: "The notes never explain how solid-state storage stores data, never say how magnetic and optical storage read data, never say why cores do not always speed a computer up, and never give the order 'address bus one way, data bus two ways' in the fetch stage.",
      quick: `**Must-know definitions**
- **Volatile**: data is lost when the power is turned off (RAM). **Non-volatile**: data is kept (ROM, secondary storage).
- **Embedded system**: a computer system with a dedicated function, built inside a larger device (microwave, washing machine, car engine control).
- **Solid-state storage**: uses **transistors** (NAND or NOR flash) with **control gates and floating gates**; electrons trapped in the floating gate represent the binary data, so it is kept without power.
- **Magnetic storage**: a read/write head **magnetises** tiny areas of a spinning platter to store 1s and 0s.
- **Optical storage**: a **laser** reads the reflection from **pits and lands** on the disc surface.
- **Address bus**: one direction (CPU to memory). **Data bus**: both directions. **Control bus**: carries signals such as read, write and clock.

**Common mistakes**
- "More cores always means faster". Only if the software can split its work across the cores.
- Saying ROM "stores the operating system". It stores the **start-up (boot) instructions**; the OS is loaded from secondary storage into RAM.
- Saying the MAR "holds the instruction". The MAR holds an **address**; the MDR holds the **data or instruction** at that address.
- Calling a router's job "connecting computers". Say it **forwards packets between networks using IP addresses**.

**Exam technique**
- Fetch stage marks come from naming the **register**, what it **holds**, and which **bus** is used.
- Storage "recommend" questions: use the scenario (portable? huge capacity? dropped often?) and compare speed, capacity, durability, portability and cost.`,
      questions: [
        {
          id: "o-computer-science-3-1",
          part: "3.1",
          paper: "P1",
          cmd: "Describe",
          marks: 4,
          stem: null,
          q: "Describe the fetch stage of the fetch-decode-execute cycle in a von Neumann computer. Refer to the registers and buses used.",
          scheme: [
            "1 mark: the program counter (PC) holds the address of the next instruction",
            "1 mark: this address is copied into the memory address register (MAR)",
            "1 mark: the address is sent along the address bus to memory",
            "1 mark: the instruction at that address is sent along the data bus to the memory data register (MDR)",
            "1 mark: the instruction is copied from the MDR into the current instruction register (CIR)",
            "1 mark: the PC is incremented (by 1) so it points to the next instruction",
            "Max 4",
          ],
          model: `- The **PC** holds the **address** of the next instruction. This address is copied into the **MAR**.
- The address is sent along the **address bus** to memory (RAM).
- The **instruction** stored at that address is sent back along the **data bus** into the **MDR**.
- The instruction is copied from the MDR into the **CIR**, ready to be decoded.
- The **PC is incremented** so it holds the address of the next instruction.`,
        },
        {
          id: "o-computer-science-3-2",
          part: "3.1",
          paper: "P1",
          cmd: "Explain",
          marks: 6,
          stem: "Ritesh edits videos and plays games. He is choosing between two laptops.\nLaptop A: 4 cores, clock speed 3.4 GHz, cache 8 MiB\nLaptop B: 8 cores, clock speed 2.8 GHz, cache 16 MiB",
          q: "Explain how the number of cores, the clock speed and the cache size each affect the performance of the CPU, and explain which laptop is likely to perform better for Ritesh.",
          scheme: [
            "1 mark: clock speed is the number of FDE cycles per second",
            "1 mark: a higher clock speed means more instructions can be processed per second (Laptop A is faster per core)",
            "1 mark: each core can process instructions independently / at the same time",
            "1 mark: more cores only help if the software can split tasks across cores",
            "1 mark: cache is very fast memory close to the CPU that stores frequently used instructions and data",
            "1 mark: a larger cache means fewer slower fetches from RAM (Laptop B)",
            "1 mark: justified choice, e.g. Laptop B, because video editing software can use many cores and it has a larger cache, even though its clock speed is lower",
            "Max 6. Choice mark only with a reason",
          ],
          model: `- **Clock speed** is the number of fetch-decode-execute cycles per second. A higher clock speed means **more instructions per second**, so each core of **Laptop A** (3.4 GHz) works faster.
- Each **core** can process instructions **at the same time** as the others. Laptop B has 8 cores, so it can do more at once, **but only if the software can split its work** between cores.
- **Cache** is very fast memory close to the CPU that holds frequently used instructions and data. A **larger cache** (Laptop B, 16 MiB) means the CPU has to fetch from slower RAM less often.
- **Choice**: Laptop B is likely to be better for Ritesh. Video editing software usually spreads its work across many cores, and the bigger cache helps too. Laptop A's higher clock speed only wins on tasks that use few cores.`,
        },
        {
          id: "o-computer-science-3-3",
          part: "3.3",
          paper: "P1",
          cmd: "Explain",
          marks: 4,
          stem: "Leena is a university student who carries her laptop on the bus every day. She is choosing between a magnetic hard disk drive (HDD) and a solid-state drive (SSD).",
          q: "Explain why an SSD is more suitable than an HDD for Leena's laptop.",
          scheme: [
            "1 mark: an SSD has no moving parts",
            "1 mark: so it is more durable / less likely to be damaged if the laptop is knocked or dropped on the bus",
            "1 mark: faster access to data / the laptop starts up and loads files faster",
            "1 mark: uses less power, so the battery lasts longer",
            "1 mark: lighter / smaller, so the laptop is easier to carry",
            "1 mark: silent / produces less heat",
            "Max 4. Points must be about the SSD being better, not a list of features",
          ],
          model: `- An SSD has **no moving parts**, so it is **more durable**: it is less likely to be damaged when the laptop is knocked about on the bus.
- It has **faster access** to data, so the laptop boots and opens files quicker.
- It uses **less power**, so Leena's battery lasts longer between charges.
- It is **lighter and smaller**, which matters for a laptop carried every day.`,
        },
        {
          id: "o-computer-science-3-4",
          part: "3.2",
          paper: "P1",
          cmd: "Describe",
          marks: 4,
          stem: "A supermarket in Phoenix uses barcode scanners at its checkouts.",
          q: "Describe how a barcode scanner is used to read a barcode and find the price of a product.",
          scheme: [
            "1 mark: the scanner shines a laser / light onto the barcode",
            "1 mark: the white spaces reflect more light than the black bars",
            "1 mark: a sensor detects the pattern of reflected light",
            "1 mark: the pattern is converted into a digital (binary) code / the product number",
            "1 mark: the number is sent to the computer, which searches the product database / file for the matching record",
            "1 mark: the price (and name) is returned and shown on the checkout screen",
            "Max 4",
          ],
          model: `- The scanner shines a **laser (light)** across the barcode.
- The **white spaces reflect more light** than the **black bars**, and a **sensor** detects the pattern of reflected light.
- The pattern is **converted into a digital code**: the product's number.
- The computer **searches the product database** for that number and returns the **price**, which is shown on the checkout screen.`,
        },
        {
          id: "o-computer-science-3-5",
          part: "3.4",
          paper: "P1",
          cmd: "State / Describe",
          marks: 5,
          stem: "The Rajcoomar family has a home network with two phones, a laptop and a smart TV, all connected to a router.",
          q: "(a) State two differences between a MAC address and an IP address. [2]\n(b) Describe the role of the router in this home network. [3]",
          scheme: [
            "(a) 1 mark per difference, max 2:",
            "MAC address is set by the manufacturer / fixed, IP address is assigned by the network and can change (dynamic)",
            "MAC address identifies the device's NIC / physical address, IP address identifies the device's location on a network / logical address",
            "MAC address is 48 bits (shown in hex); IPv4 address is 32 bits, IPv6 is 128 bits",
            "(b) 1 mark: connects the home network to the internet / to other networks",
            "(b) 1 mark: receives packets and forwards them towards their destination using the IP address",
            "(b) 1 mark: sends incoming packets to the correct device on the home network",
            "(b) 1 mark: assigns (dynamic) IP addresses to devices on the home network",
            "(b) Max 3",
          ],
          model: `**(a)**
- A **MAC address** is **set by the manufacturer** and does not change; an **IP address** is **assigned by the network** and can change.
- A MAC address is **48 bits**; an IPv4 address is **32 bits** (IPv6 is 128 bits).

**(b)**
- The router **connects the home network to the internet** (another network).
- It reads the **destination IP address** on each packet and **forwards** it towards its destination.
- It sends incoming packets to the **correct device**, for example the video stream to the smart TV, and it **assigns IP addresses** to the phones, laptop and TV.`,
        },
      ],
      games: [
        {
          name: "CPU Kitchen",
          idea: "The CPU is a restaurant kitchen: the PC is the order board, the MAR is the waiter's notepad, the MDR is the serving tray, the CIR is the chef's ticket rail and RAM is the pantry.",
          how: "Players drag an address and then an instruction between stations in the correct order. The address can only travel on the one-way 'address corridor', the instruction comes back on the two-way 'data corridor'. Getting the order wrong spills the tray. Later levels add cache shelves that make repeat orders faster and a second chef (core) that only helps on recipes that can be split.",
          teaches: "3.1",
        },
        {
          name: "Storage Shop Counter",
          idea: "Customers walk into a Mauritian tech shop with a need (a diver's camera, a school server, a film archive) and the student recommends storage.",
          how: "Each customer card lists needs such as 'dropped often', 'huge capacity', 'cheap per GB', 'must keep without power'. The student picks magnetic, optical, solid-state, cloud or RAM/ROM and must tick the two reasons that justify it. Wrong reasons cost a star even if the device is right.",
          teaches: "3.3, 3.2",
        },
      ],
    },
    "4": {
      gaps: "The notes never show the hardware, firmware, OS, application layering, never say the processor checks for interrupts at the end of each cycle or that interrupts have priorities, and never explain what an assembler is or why assembly is still used.",
      quick: `**Must-know definitions**
- **Layers**: applications run **on** the operating system, the OS runs **on** the firmware, and the firmware runs **on** the hardware.
- **Firmware**: software stored in non-volatile memory (ROM) that controls the hardware and loads the OS (the bootloader).
- **Interrupt**: a signal sent from a device or from software to the processor, asking for the processor's attention.
- **ISR (interrupt service routine)**: the code that handles one particular interrupt.
- **Assembly language**: a low-level language that uses mnemonics (such as LDA, ADD); it is turned into machine code by an **assembler**.

**Common mistakes**
- Saying an interrupt stops the computer. The current task is **paused and its state saved**, then **resumed**.
- Forgetting **priority**: a higher-priority interrupt is handled first; a lower one waits.
- Saying a compiler "runs" the program. It **translates** it into an executable file, which is run later.
- Calling an IDE a language. It is a **program** that helps you write code.

**Exam technique**
- Interrupt sequence: signal -> checked at the end of the FDE cycle -> priority checked -> state saved -> ISR runs -> state restored -> task resumes.
- Compiler vs interpreter: link each point to a person. Programmer while testing = interpreter (stops at the error line). Customer = compiled executable (no source code given away, no translator needed).
- IDE features: name the feature **and** say how it helps, for one mark each.`,
      questions: [
        {
          id: "o-computer-science-4-1",
          part: "4.1",
          paper: "P1",
          cmd: "Describe",
          marks: 4,
          stem: null,
          q: "Describe four functions of an operating system.",
          scheme: [
            "1 mark per function described, max 4:",
            "Managing files: creating, naming, saving, moving and deleting files and folders",
            "Managing memory: allocating RAM to programs and moving data in and out of memory",
            "Managing peripherals and drivers: communicating with input and output devices",
            "Managing multitasking: sharing processor time between programs",
            "Providing a user interface (e.g. GUI or command line)",
            "Providing security: user accounts and passwords / access rights",
            "Handling interrupts",
            "Managing users / providing platform for applications to run",
          ],
          model: `- **File management**: lets the user create, save, rename, move and delete files and folders.
- **Memory management**: decides which part of RAM each running program uses, and moves data in and out of memory.
- **Peripheral management**: uses **drivers** to communicate with devices such as printers and keyboards.
- **Security**: controls **user accounts and passwords** so only allowed users can log in and open files.`,
        },
        {
          id: "o-computer-science-4-2",
          part: "4.1",
          paper: "P1",
          cmd: "Describe",
          marks: 5,
          stem: "Rohan is typing an essay in a word processor. While he types, the printer runs out of paper.",
          q: "Describe how the interrupt from the printer is handled.",
          scheme: [
            "1 mark: the printer sends an interrupt signal to the processor",
            "1 mark: the processor checks for interrupts at the end of each FDE cycle",
            "1 mark: the priority of the interrupt is checked / it is handled if higher priority than the current task",
            "1 mark: the current task (word processor) is paused and its state / register contents are saved",
            "1 mark: the interrupt service routine (ISR) for the printer is run, e.g. an 'out of paper' message is displayed",
            "1 mark: when the ISR is finished the saved state is restored / reloaded",
            "1 mark: the word processor continues from where it stopped",
            "Max 5",
          ],
          model: `- The printer sends an **interrupt signal** to the processor.
- At the **end of the current fetch-decode-execute cycle**, the processor checks for interrupts and compares the interrupt's **priority** with the current task.
- The word processor is **paused** and its **state (register contents) is saved**.
- The **interrupt service routine** for the printer runs, for example showing "Printer out of paper".
- The saved state is **restored** and the word processor **resumes** exactly where Rohan left off.`,
        },
        {
          id: "o-computer-science-4-3",
          part: "4.2",
          paper: "P1",
          cmd: "Explain",
          marks: 4,
          stem: "Mélanie is writing a booking app for a dive centre in Grand Baie. She uses an interpreter while she writes and tests the app, and a compiler when it is finished and ready to sell.",
          q: "Explain why she uses each translator at these stages.",
          scheme: [
            "Interpreter, max 2:",
            "1 mark: translates and runs the code one line at a time",
            "1 mark: stops at the line with an error, so she can find and fix errors quickly / see partial results",
            "1 mark: no need to translate the whole program again after each small change",
            "Compiler, max 2:",
            "1 mark: produces an executable file, so customers can run it without a translator",
            "1 mark: the source code is not given to customers / cannot easily be copied or changed",
            "1 mark: the compiled program runs faster",
          ],
          model: `**While testing (interpreter)**
- An interpreter translates and runs the code **one line at a time** and **stops at the line with an error**, so Mélanie can see exactly where the problem is and fix it straight away.

**When finished (compiler)**
- A compiler translates the whole program into an **executable file**, so the dive centre can run the app **without needing a translator**.
- Customers get the executable, **not the source code**, so her code cannot easily be copied or changed, and the compiled program also **runs faster**.`,
        },
        {
          id: "o-computer-science-4-4",
          part: "4.2",
          paper: "P1",
          cmd: "Give / State",
          marks: 3,
          stem: "A programmer writes the control program for a microwave oven's embedded system in assembly language.",
          q: "(a) Give two reasons why assembly language might be chosen for this program. [2]\n(b) State the type of translator needed for assembly language. [1]",
          scheme: [
            "(a) 1 mark per reason, max 2:",
            "Allows direct control / manipulation of the hardware (e.g. specific registers or memory locations)",
            "Code can be written to be very efficient / run fast",
            "Uses less memory, which suits an embedded system with limited memory",
            "Can use special machine-dependent instructions of that processor",
            "(b) 1 mark: assembler",
          ],
          model: `**(a)**
- Assembly allows **direct manipulation of the hardware**, such as specific memory locations used to control the heater and timer.
- The code can be made **very efficient**, using **little memory**, which suits an embedded system with limited memory.

**(b)** An **assembler**.`,
        },
        {
          id: "o-computer-science-4-5",
          part: "4.2",
          paper: "P1",
          cmd: "Describe",
          marks: 6,
          stem: null,
          q: "Describe three features of an integrated development environment (IDE) and explain how each one helps a programmer.",
          scheme: [
            "1 mark for each feature named, 1 mark for how it helps, max 3 features (6 marks):",
            "Code editor: lets code be typed and edited in one place, with line numbers",
            "Run-time environment: lets the program be run and tested inside the IDE / see outputs",
            "Translator (compiler/interpreter) built in: program can be translated and run without other software",
            "Error diagnostics: highlights or reports errors and where they are, so they are found quickly",
            "Auto-completion: suggests the rest of keywords/identifiers, saving time and reducing spelling errors",
            "Auto-correction: fixes simple mistakes in keywords automatically",
            "Prettyprint: colour-codes keywords and indents code, making it easier to read and spot errors",
          ],
          model: `- **Error diagnostics**: the IDE highlights errors and shows the **line** they are on, so the programmer **finds and fixes errors faster**.
- **Auto-completion**: as the programmer types, the IDE **suggests** the rest of a keyword or variable name, which **saves time** and stops spelling mistakes in identifiers.
- **Prettyprint**: keywords are **colour-coded** and code is **indented** automatically, so the code is **easier to read** and missing ENDIFs or wrong nesting stand out.`,
        },
      ],
      games: [
        {
          name: "Interrupt Juggler",
          idea: "The player is a processor finishing tasks on a conveyor belt while interrupts pop up with priority numbers.",
          how: "A task card is being worked on when interrupt cards appear (keyboard, printer out of paper, divide by zero, timer). The player must drag the current task to a 'saved state' shelf, run the matching ISR card, then restore the task. Lower-priority interrupts that are handled first, or tasks not saved, lose points. Interrupts can only be accepted at the end of a cycle, shown by a flashing bell.",
          teaches: "4.1",
        },
        {
          name: "Translator Tunnel",
          idea: "The same buggy program is sent down two tunnels, one compiler and one interpreter, and students predict what comes out.",
          how: "Students see a short program with a planted error. They bet on what each tunnel will produce: an error report listing all errors and no executable, or output up to the bad line then a stop. Then they run it and see. Later rounds add an assembler tunnel for mnemonic code and an IDE toolkit where they unlock features such as auto-completion to fix the program faster.",
          teaches: "4.2",
        },
      ],
    },
    "5": {
      gaps: "The notes never name the three parts of a URL in exam words, never separate the web browser from the web server, never explain a DoS versus a DDoS or how to stop a brute-force attack, and never say why blockchain needs no central bank.",
      quick: `**Must-know definitions**
- **URL parts**: protocol (https), domain name (www.example.mu), web page or file name (/menu.html).
- **Web browser**: software on the user's device that requests, receives and **renders** HTML. **Web server**: the computer that stores the website and sends pages when requested.
- **Digital currency**: money that exists only electronically; it can be **decentralised** (no bank controls it) when blockchain is used.
- **DDoS**: a **distributed** denial of service attack, where many infected computers (a **botnet**) flood a server with requests at the same time.

**Common mistakes**
- Saying the internet and the World Wide Web are the same. The internet is the **infrastructure**; the web is the **collection of web pages** accessed through it.
- Saying a cookie is a virus or a program. It is a small **text file** of data.
- Mixing phishing (fake email or message, user clicks a link) with pharming (code or a changed DNS entry sends the user to a fake site **even when they type the correct URL**).
- Saying a firewall stops phishing. It mainly **filters traffic**; phishing needs user awareness and checking links.

**Exam technique**
- Threat questions: describe the threat, say what is at risk, then give a **matching** protection. One threat, one prevention, no repeats.
- Brute-force prevention: long and complex passwords, **lock the account after a set number of failed attempts**, two-step verification.
- Blockchain answers must mention the **previous block's hash**.`,
      questions: [
        {
          id: "o-computer-science-5-1",
          part: "5.1",
          paper: "P1",
          cmd: "Explain",
          marks: 2,
          stem: null,
          q: "Explain the difference between the internet and the World Wide Web.",
          scheme: [
            "1 mark: the internet is a global network of interconnected networks / the infrastructure (hardware and connections)",
            "1 mark: the World Wide Web is the collection of websites and web pages that are accessed using the internet",
          ],
          model: `- The **internet** is the global **network of networks**: the infrastructure of devices, cables and connections.
- The **World Wide Web** is the **collection of websites and web pages** that are accessed **using** the internet (through a browser using HTTP or HTTPS).`,
        },
        {
          id: "o-computer-science-5-2",
          part: "5.1",
          paper: "P1",
          cmd: "Describe",
          marks: 5,
          stem: "Priya types the URL https://www.bloomscafe.mu/menu.html into her web browser.",
          q: "Describe how the web page is located and displayed in her browser.",
          scheme: [
            "1 mark: the browser sends the domain name (www.bloomscafe.mu) to a DNS server",
            "1 mark: the DNS server looks up the matching IP address",
            "1 mark: if it does not have it, the request is passed to another DNS server",
            "1 mark: the IP address is returned to the browser",
            "1 mark: the browser sends a request to the web server at that IP address for the page menu.html",
            "1 mark: the web server sends the HTML for the page to the browser",
            "1 mark: the browser renders / interprets the HTML to display the page",
            "Max 5",
          ],
          model: `- Priya's browser sends the **domain name** www.bloomscafe.mu to a **DNS server**.
- The DNS server finds the matching **IP address**. If it does not hold it, it **asks another DNS server**.
- The **IP address is returned** to the browser.
- The browser uses the IP address to send a request to the **web server** for **menu.html**, using HTTPS.
- The web server sends the **HTML** back and the browser **renders** it so Priya sees the menu.`,
        },
        {
          id: "o-computer-science-5-3",
          part: "5.1",
          paper: "P1",
          cmd: "Explain",
          marks: 4,
          stem: "An online bookshop in Rose-Hill uses session cookies and persistent cookies on its website.",
          q: "Explain the difference between session cookies and persistent cookies, giving one use of each for the bookshop.",
          scheme: [
            "1 mark: session cookies are temporary / stored in memory and deleted when the browser is closed",
            "1 mark: use, e.g. remembering the items in the shopping basket while the customer browses",
            "1 mark: persistent cookies are saved on the user's device and stay until their expiry date or until deleted",
            "1 mark: use, e.g. remembering login details / language preference / tracking browsing to show recommended books",
          ],
          model: `- A **session cookie** is **temporary**: it is deleted when the browser is **closed**. The bookshop uses it to remember the **books in the basket** while the customer moves between pages.
- A **persistent cookie** is **saved on the device** and stays until its **expiry date** (or until the user deletes it). The bookshop uses it to **remember the customer's login** or to **recommend books** based on what they looked at last time.`,
        },
        {
          id: "o-computer-science-5-4",
          part: "5.2",
          paper: "P1",
          cmd: "Explain",
          marks: 4,
          stem: null,
          q: "Explain how blockchain is used to make digital currency transactions secure.",
          scheme: [
            "1 mark: blockchain is a decentralised digital ledger / record of all transactions",
            "1 mark: copies of the blockchain are held on many computers in the network / no single central authority",
            "1 mark: each block stores transaction data, a timestamp and a hash of the block",
            "1 mark: each block also stores the hash of the previous block, linking the blocks",
            "1 mark: if a block is changed, its hash changes and no longer matches the next block, so tampering is detected",
            "Max 4",
          ],
          model: `- A blockchain is a **decentralised digital ledger** of every transaction. Copies are held on **many computers**, so no single bank controls it.
- Each **block** stores the transaction data, a **timestamp**, its own **hash** and the **hash of the previous block**.
- If someone tries to change a transaction, that block's **hash changes**, so it **no longer matches** the hash stored in the next block. The chain is broken and the tampering is **detected**.`,
        },
        {
          id: "o-computer-science-5-5",
          part: "5.3",
          paper: "P1",
          cmd: "Describe",
          marks: 6,
          stem: "The MauriSave bank in Port Louis is worried about three threats to its online banking customers: phishing, pharming and brute-force attacks.",
          q: "For each threat, describe what it is and give one way the bank or its customers can help prevent it.",
          scheme: [
            "For each threat: 1 mark description, 1 mark matching prevention (max 2 per threat, 6 total)",
            "Phishing: legitimate-looking email/message sent to trick the user into clicking a link or giving personal details",
            "Phishing prevention: do not click links in unexpected emails / check the sender address and spelling / staff and customer training / spam filters",
            "Pharming: malicious code installed or DNS entry changed so the user is redirected to a fake website even when the correct URL is typed",
            "Pharming prevention: anti-malware to remove the code / check the URL and padlock (HTTPS certificate) before entering details",
            "Brute-force: trying many combinations of passwords until the correct one is found",
            "Brute-force prevention: lock the account after a set number of failed attempts / strong, long passwords / two-step verification",
            "Do not award the same prevention twice",
          ],
          model: `- **Phishing**: a criminal sends an email that **looks like it comes from MauriSave**, asking the customer to click a link and enter their login details on a fake page. **Prevention**: customers should **not click links in unexpected emails** and should check the sender's address and spelling.
- **Pharming**: **malicious code** on the customer's computer (or a changed DNS entry) **redirects** them to a fake bank site **even when they type the correct URL**. **Prevention**: use **anti-malware** to find and remove the code, and check the **URL and HTTPS padlock** before logging in.
- **Brute-force attack**: a program **tries many passwords** one after another until one works. **Prevention**: the bank **locks the account after a set number of failed attempts**, and customers use long, complex passwords.`,
        },
      ],
      games: [
        {
          name: "DNS Delivery Rider",
          idea: "A delivery rider must deliver a web page to a browser but only knows the shop's name, not its address.",
          how: "The rider visits DNS 'information booths' on a map of Mauritius. Some booths know the IP address, others point to another booth. Once the rider has the IP address they collect the HTML from the web server and bring it back; the browser then 'renders' it by assembling page pieces. Players are timed and must place each step card in order on the way.",
          teaches: "5.1",
        },
        {
          name: "Inbox Inspector",
          idea: "Students work the security desk at a fictional Mauritian bank, sorting incoming messages, pop-ups and login logs into threat types.",
          how: "Each item (a spoofed email, a login log with 400 failed tries, a website with a wrong domain, a traffic spike graph) must be labelled phishing, pharming, brute-force, DDoS, malware or safe, then matched to a defence card. A blockchain side-quest lets them change one block's amount and watch every later hash turn red.",
          teaches: "5.3, 5.2",
        },
      ],
    },
    "6": {
      gaps: "The notes never say why an ADC is needed, never stress that the microprocessor (not the sensor) makes the decision, never separate AI from a robot, and never explain what an inference engine actually does with the rules.",
      quick: `**Must-know definitions**
- **Sensor**: an input device that measures a physical quantity and sends the reading to the microprocessor.
- **Actuator**: an output device that causes movement or a physical change (motor, valve, pump, heater, solenoid).
- **ADC (analogue to digital converter)**: needed because sensor readings are usually **analogue**, but the microprocessor only processes **digital** data.
- **Robot characteristics**: a **mechanical structure**, **electrical components** (sensors, microprocessor, actuators) and it is **programmable**.
- **AI characteristics**: collecting data, applying rules to that data, and the ability to **reason** and to **learn and adapt**.
- **Machine learning**: the program changes its own rules or data from experience, so its performance improves without being reprogrammed.

**Common mistakes**
- Saying "the sensor turns on the heater". The sensor only **measures**; the microprocessor **compares** and sends a signal to the **actuator**.
- Forgetting the loop: the system **repeats continuously**.
- Saying every robot uses AI. Many robots just follow a fixed program.
- Listing "job losses" as the only disadvantage. Add cost, maintenance and that robots cannot easily deal with unexpected situations.

**Exam technique**
- Automated system answers: name the **sensor** for the scenario, ADC, **stored value**, comparison, **named actuator**, what it does, repeat.
- Expert system answers: user interface asks questions, **inference engine** applies the **rule base** to the **knowledge base** and the answers, a diagnosis (often with a probability) is shown.`,
      questions: [
        {
          id: "o-computer-science-6-1",
          part: "6.1",
          paper: "P1",
          cmd: "Describe",
          marks: 6,
          stem: "A sugar cane estate in the north of Mauritius uses an automated irrigation system to keep the soil moist.",
          q: "Describe how the automated irrigation system uses sensors, a microprocessor and actuators to keep the soil at the right moisture level.",
          scheme: [
            "1 mark: a moisture sensor measures the moisture level of the soil",
            "1 mark: the analogue reading is converted to digital using an ADC",
            "1 mark: the reading is sent to the microprocessor",
            "1 mark: the microprocessor compares the reading with a stored value / pre-set range",
            "1 mark: if the soil is too dry, the microprocessor sends a signal to an actuator to open a valve / turn on a pump",
            "1 mark: if the moisture is at or above the stored value, the microprocessor sends a signal to close the valve / turn off the pump",
            "1 mark: the process repeats continuously",
            "Max 6. 'Sensor controls the valve' scores no mark for that point",
          ],
          model: `- A **moisture sensor** in the field measures the soil moisture.
- The reading is analogue, so an **ADC** converts it to digital and it is sent to the **microprocessor**.
- The microprocessor **compares** the reading with a **stored value**.
- If the soil is **too dry**, the microprocessor sends a signal to an **actuator** that **opens a valve** (or starts a pump) to water the cane.
- When the reading reaches the stored value, the microprocessor signals the actuator to **close the valve**.
- This **repeats continuously**, so the soil stays at the right moisture level.`,
        },
        {
          id: "o-computer-science-6-2",
          part: "6.2",
          paper: "P1",
          cmd: "State",
          marks: 3,
          stem: null,
          q: "State the three characteristics of a robot.",
          scheme: [
            "1 mark: it has a mechanical structure / framework",
            "1 mark: it has electrical components, such as sensors, a microprocessor and actuators",
            "1 mark: it is programmable",
          ],
          model: `- A **mechanical structure** (framework).
- **Electrical components**, such as sensors, a microprocessor and actuators.
- It is **programmable**.`,
        },
        {
          id: "o-computer-science-6-3",
          part: "6.2",
          paper: "P1",
          cmd: "Explain",
          marks: 4,
          stem: "A textile factory in Mauritius plans to use robots to cut and stitch T-shirts.",
          q: "Explain two advantages and two disadvantages to the factory of using robots.",
          scheme: [
            "Advantages, 1 mark each, max 2:",
            "Can work 24/7 without breaks, so more T-shirts are produced",
            "Consistent / accurate cutting and stitching, so fewer faulty T-shirts and less wasted fabric",
            "Lower running cost than paying wages over time",
            "Disadvantages, 1 mark each, max 2:",
            "High initial cost to buy and install",
            "Need regular maintenance / expensive repairs; production stops if a robot breaks down",
            "Need to be reprogrammed for new designs / cannot easily handle unusual situations",
            "Staff may need retraining / workers may lose jobs, which can harm staff morale",
          ],
          model: `**Advantages**
- Robots can work **24/7 without breaks**, so the factory produces **more T-shirts**.
- They cut and stitch **consistently and accurately**, so there are **fewer faulty T-shirts** and less fabric is wasted.

**Disadvantages**
- They have a **high initial cost** to buy and install.
- They need **regular maintenance**, and if one breaks down production stops; they also need **reprogramming** whenever the T-shirt design changes.`,
        },
        {
          id: "o-computer-science-6-4",
          part: "6.3",
          paper: "P1",
          cmd: "Explain",
          marks: 5,
          stem: "A garage in Quatre Bornes uses an expert system to help mechanics find faults in cars.",
          q: "Explain how the expert system is used to find a fault in a car.",
          scheme: [
            "1 mark: the user interface asks the mechanic questions about the car (e.g. symptoms)",
            "1 mark: the mechanic enters answers through the interface",
            "1 mark: the knowledge base stores facts about cars and faults",
            "1 mark: the rule base stores IF...THEN rules",
            "1 mark: the inference engine applies the rules in the rule base to the facts and the answers given",
            "1 mark: the inference engine may ask further questions to narrow down the fault",
            "1 mark: the system outputs a possible fault / diagnosis, possibly with a probability or suggested repair",
            "Max 5",
          ],
          model: `- The **user interface** asks the mechanic questions, for example "Does the engine turn over?", and the mechanic **enters the answers**.
- The **knowledge base** holds facts about cars and their faults, and the **rule base** holds **IF...THEN** rules.
- The **inference engine** applies the **rules** to the **facts and the answers**, and decides which question to ask next to narrow down the fault.
- The system **outputs a diagnosis**, such as "battery fault", often with a **probability** and a suggested repair.`,
        },
        {
          id: "o-computer-science-6-5",
          part: "6.3",
          paper: "P1",
          cmd: "Explain",
          marks: 3,
          stem: "A streaming app recommends films to users. The more the user watches, the better the recommendations become.",
          q: "Explain how this is an example of machine learning.",
          scheme: [
            "1 mark: the program collects data about what the user watches / rates / skips",
            "1 mark: it uses this data to change its own rules / model, without being reprogrammed by a person",
            "1 mark: so its recommendations improve over time / it learns and adapts",
            "1 mark: it can find patterns in data from many users that were not programmed in",
            "Max 3",
          ],
          model: `- The app **collects data** about which films the user watches, finishes and skips.
- It uses that data to **adjust its own rules**, without a programmer having to rewrite the program.
- So its **performance improves** over time: it has **learnt and adapted** to the user's taste, which is what machine learning means.`,
        },
      ],
      games: [
        {
          name: "Greenhouse Keeper",
          idea: "Students program the microprocessor of a Pamplemousses greenhouse by setting stored values and rules, then watch a day of weather play out at speed.",
          how: "Sensors (temperature, light, moisture, humidity) send readings through an ADC gauge. Students set the stored value and the actuator for each rule (open window motor, sprinkler valve, heater). The simulated day throws heat waves and storms; plants wilt if rules are missing or the loop is switched off. Score is plant health at sunset.",
          teaches: "6.1",
        },
        {
          name: "Rule Base Builder",
          idea: "Teams build a tiny expert system that diagnoses a bicycle fault, then swap and try to break each other's system.",
          how: "Each team writes facts on blue cards and IF...THEN rules on yellow cards. Another student plays the inference engine, asking questions and following the rules literally. The 'customer' team gives a mystery fault; if the engine reaches the wrong diagnosis, the builders must add or fix a rule. A machine learning round lets the engine update a rule after each wrong answer.",
          teaches: "6.3, 6.2",
        },
      ],
    },
    "7": {
      gaps: "The notes never give the exact 2210 meaning of boundary versus extreme data, never show a trace table filled in, never show a bubble sort or linear search written out in full, and never name the four parts of a system (inputs, processes, outputs, storage) used in decomposition.",
      quick: `**Must-know definitions**
- **Decomposition** splits a system into **inputs, processes, outputs and storage**, then into smaller sub-systems.
- **Extreme data**: the **largest and smallest values that are accepted** (for 1 to 40: 1 and 40).
- **Boundary data**: for each end of the range, the value that is accepted **and** the value just outside that is rejected (for 1 to 40: 1 and 0, 40 and 41).
- **Abnormal data**: data that should be **rejected** (for 1 to 40: 75, -3, "ten").
- **Validation**: an automatic check that data is **reasonable/sensible** before it is accepted. **Verification**: checking data has been **copied or entered correctly** (double entry, visual check).
- **Linear search**: checks each item in order until the item is found or the end of the list is reached.

**Common mistakes**
- Saying validation checks data is **correct**. A valid age of 15 could still be the wrong age.
- In trace tables, writing a value in every row. Only write a value when it **changes**, and show every output.
- Off-by-one loop limits: a loop to Index < 50 never checks element 50.

**Exam technique**
- "Identify and correct the error": quote the line, then write the full corrected line.
- Writing an algorithm: initialise totals and counters **before** the loop; output **after** it.
- Bubble sort for full marks: nested loops (or REPEAT with a flag), compare neighbours, swap with Temp, and a **Swapped** flag to stop early.`,
      questions: [
        {
          id: "o-computer-science-7-1",
          part: "7",
          paper: "P2",
          cmd: "Give",
          marks: 4,
          stem: "A program asks a teacher to enter the number of students in a class. The number must be a whole number from 1 to 40 inclusive.",
          q: "Give one example of each type of test data for this input, and the reason for choosing it:\n(a) normal (b) abnormal (c) extreme (d) boundary",
          scheme: [
            "1 mark: normal, any whole number from 2 to 39, e.g. 25, which should be accepted",
            "1 mark: abnormal, e.g. 55, -4, 'twenty', which should be rejected",
            "1 mark: extreme, 1 or 40, the smallest/largest value that is accepted",
            "1 mark: boundary, a pair such as 40 and 41 (or 1 and 0): 40 accepted and 41 rejected",
            "Example and reason both needed for each mark",
          ],
          model: `- **(a) Normal**: 25. A typical value inside the range, so it should be **accepted**.
- **(b) Abnormal**: 55. Outside the range, so it should be **rejected**.
- **(c) Extreme**: 40. The **largest value that should be accepted**.
- **(d) Boundary**: 40 and 41. 40 is the last value accepted and 41 is the first value rejected, so this tests the **edge of the range** from both sides.`,
        },
        {
          id: "o-computer-science-7-2",
          part: "7",
          paper: "P2",
          cmd: "Complete",
          marks: 4,
          stem: `This algorithm processes numbers until -1 is entered.

~~~
Count ← 0
Total ← 0
Max ← 0
INPUT Num
WHILE Num <> -1 DO
    IF Num > Max THEN
        Max ← Num
    ENDIF
    IF MOD(Num, 2) = 0 THEN
        Count ← Count + 1
    ENDIF
    Total ← Total + Num
    INPUT Num
ENDWHILE
OUTPUT Total, Count, Max
~~~`,
          q: "Complete a trace table for the algorithm using the input data: 7, 12, 4, 15, -1",
          scheme: [
            "1 mark: Max column correct: 0, 7, 12, 15",
            "1 mark: Count column correct: 0, 1, 2",
            "1 mark: Total column correct: 0, 7, 19, 23, 38",
            "1 mark: Num column correct and output 38, 2, 15",
          ],
          model: `First I check what each part does: Max keeps the biggest number, Count counts **even** numbers (remainder 0 when divided by 2), Total adds everything. -1 stops the loop and is **not** added.

| Num | Max | Count | Total | OUTPUT |
|---|---|---|---|---|
| | 0 | 0 | 0 | |
| 7 | 7 | | 7 | |
| 12 | 12 | 1 | 19 | |
| 4 | | 2 | 23 | |
| 15 | 15 | | 38 | |
| -1 | | | | 38, 2, 15 |

Check: 7 + 12 + 4 + 15 = 38, the even numbers are 12 and 4 (Count 2), and the largest is 15.`,
        },
        {
          id: "o-computer-science-7-3",
          part: "7",
          paper: "P2",
          cmd: "Identify and correct",
          marks: 6,
          stem: `This algorithm should search the array Names[1:50] for a name entered by the user, and output its position. It contains three errors.

~~~
01  Found ← TRUE
02  Index ← 1
03  INPUT SearchName
04  WHILE Found = FALSE AND Index < 50 DO
05      IF Names[Index] = SearchName THEN
06          Found ← TRUE
07      ENDIF
08      Index ← Index + 1
09  ENDWHILE
10  IF Found = TRUE THEN
11      OUTPUT SearchName, " found at position ", Index
12  ELSE
13      OUTPUT "Not found"
14  ENDIF
~~~`,
          q: "Identify the line number of each error and write the corrected line.",
          scheme: [
            "1 mark: line 01 identified",
            "1 mark: correction: Found ← FALSE",
            "1 mark: line 04 identified",
            "1 mark: correction: WHILE Found = FALSE AND Index <= 50 DO (accept Index < 51)",
            "1 mark: line 11 identified",
            "1 mark: correction: OUTPUT SearchName, \" found at position \", Index - 1",
            "Correction mark only if it fixes the error without creating a new one",
          ],
          model: `I dry-run it in my head first. If Found starts TRUE, the loop never runs, so nothing is ever searched. That is error 1.

- **Line 01**: Found must start as FALSE, otherwise the loop condition is false straight away.
  Corrected: **Found ← FALSE**
- **Line 04**: Index < 50 stops before checking Names[50], so the last name is never searched.
  Corrected: **WHILE Found = FALSE AND Index <= 50 DO**
- **Line 11**: Index is increased on line 08 after the name is found, so it is one too big.
  Corrected: **OUTPUT SearchName, " found at position ", Index - 1**`,
        },
        {
          id: "o-computer-science-7-4",
          part: "7",
          paper: "P2",
          cmd: "Write an algorithm",
          marks: 6,
          stem: "The prices of 8 items in a Mahébourg shop are stored in the array Prices[1:8] (REAL).",
          q: "Write an algorithm in pseudocode that uses a bubble sort to put the prices into ascending order. The algorithm should stop as soon as no swaps are made in a pass.",
          scheme: [
            "1 mark: outer loop that repeats the passes",
            "1 mark: inner loop through the array with correct limits (1 to 7, or reducing each pass)",
            "1 mark: compares adjacent elements, Prices[Index] > Prices[Index + 1]",
            "1 mark: swaps using a temporary variable",
            "1 mark: flag set to FALSE at the start of each pass and TRUE when a swap is made",
            "1 mark: outer loop stops when no swaps are made in a pass",
          ],
          model: `**Understand**: ascending means smallest first. Bubble sort compares **neighbours** and swaps them if they are in the wrong order. After each pass the largest remaining value has 'bubbled' to the end.

**Decompose**: (1) repeat passes, (2) in each pass loop through the neighbours, (3) compare and swap with a Temp variable, (4) remember if any swap happened, (5) stop when a pass has no swaps.

**Pseudocode**:

~~~
Last ← 8
REPEAT
    Swapped ← FALSE
    FOR Index ← 1 TO Last - 1
        IF Prices[Index] > Prices[Index + 1] THEN
            // swap the neighbours using Temp so no value is lost
            Temp ← Prices[Index]
            Prices[Index] ← Prices[Index + 1]
            Prices[Index + 1] ← Temp
            Swapped ← TRUE
        ENDIF
    NEXT Index
    Last ← Last - 1   // the last item is now in place
UNTIL Swapped = FALSE OR Last = 1
~~~

**Check**: with 30, 10, 20 the first pass swaps 30 and 10, then 30 and 20, giving 10, 20, 30. The next pass makes no swaps, so Swapped stays FALSE and the loop stops.`,
        },
        {
          id: "o-computer-science-7-5",
          part: "7",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: "A clinic in Mahébourg enters patients' dates of birth and phone numbers into a computer system.",
          q: "Explain the difference between validation and verification. Give one example of each that the clinic could use.",
          scheme: [
            "1 mark: validation is an automatic check by the computer that data is reasonable / sensible / meets set rules",
            "1 mark: validation example, e.g. a range check that the date of birth is not in the future / a length or format check on the phone number",
            "1 mark: verification checks that data has been entered or copied accurately / matches the original",
            "1 mark: verification example, e.g. double entry of the phone number, or a visual check against the patient's form",
          ],
          model: `- **Validation** is an **automatic check** by the computer that the data is **reasonable** and follows set rules. Example: a **format check** that the phone number has the right number of digits, or a **range check** that the date of birth is not in the future.
- **Verification** checks that the data has been **entered accurately**, matching the original. Example: **double entry**, where the receptionist types the phone number twice and the computer checks both match, or a **visual check** against the patient's form.`,
        },
      ],
      games: [
        {
          name: "Trace Race",
          idea: "Two players race to dry-run the same short algorithm, but the input data is revealed one value at a time like a card draw.",
          how: "The algorithm sits on screen with a blank trace table. Each turn a new input card flips over and players fill only the cells that change. A wrong cell freezes that player for 5 seconds. A final 'output' cell must match. Algorithms rotate between totalling, counting, max/min and a loop that ends on a rogue value.",
          teaches: "7",
        },
        {
          name: "Boundary Bouncers",
          idea: "Students are bouncers at a nightclub door with a validation rule (for example age 18 to 60, or a 4-digit PIN).",
          how: "A queue of data 'guests' arrives. Players accept or reject each one and also tag it normal, abnormal, extreme or boundary. Later levels ask them to write the test plan first: they must pick the guests that would prove the door rule works, including both sides of each boundary.",
          teaches: "7",
        },
      ],
    },
    "8": {
      gaps: "The notes write MOD and DIV as operators but the 2210 pseudocode writes them as library routines MOD(x, y) and DIV(x, y), they never mention ROUND or RANDOM, never show FUNCTION and PROCEDURE syntax with parameters and RETURNS, and never explain how to plan the 15-mark scenario question.",
      quick: `**Must-know definitions**
- **Library routines** in 2210 pseudocode: MOD(17, 5) = 2, DIV(17, 5) = 3, ROUND(3.567, 2) = 3.57, RANDOM() gives a random number between 0 and 1.
- **String routines**: LENGTH("Flacq") = 5, SUBSTRING("Flacq", 1, 3) = "Fla" (start position, then how many characters; the first character is position 1), UCASE, LCASE.
- **Function**: a sub-program that **returns a value**, so it is used in an expression: Cost ← CalcFare(12, TRUE).
- **Procedure**: a sub-program that does a task but **does not return a value**: CALL ShowMenu().
- **Parameter**: a value passed into a procedure or function.
- **Local variable**: declared inside a sub-program, only exists there. **Global variable**: can be used anywhere in the program.

**Syntax to copy**

~~~
FUNCTION Average(Total : REAL, Count : INTEGER) RETURNS REAL
    RETURN Total / Count
ENDFUNCTION

PROCEDURE Line(Size : INTEGER)
    FOR i ← 1 TO Size
        OUTPUT "*"
    NEXT i
ENDPROCEDURE
~~~

**Common mistakes**
- Forgetting to **initialise** totals to 0 before a loop.
- Using a FOR loop for input validation. Use WHILE or REPEAT, because you do not know how many tries are needed.
- Mixing up the order of indexes in a 2D array. Decide "[row, column]" and stick to it.

**Exam technique (15-mark scenario)**
- Read the task, then tick off every requirement as you code it. Each requirement is worth marks.
- Use the array names given in the question exactly, add comments, use meaningful identifiers, validate every input, and output with a message.`,
      questions: [
        {
          id: "o-computer-science-8-1",
          part: "8.1",
          paper: "P2",
          cmd: "State",
          marks: 4,
          stem: "A bus company in Flacq stores data about each journey.",
          q: "State the most suitable data type for each item:\n(a) the number of seats on the bus\n(b) the ticket price in rupees, e.g. 38.50\n(c) whether the ticket is a return ticket\n(d) the first letter of the passenger's surname",
          scheme: [
            "1 mark: (a) INTEGER",
            "1 mark: (b) REAL",
            "1 mark: (c) BOOLEAN",
            "1 mark: (d) CHAR",
          ],
          model: `- **(a) INTEGER**: seats are always a whole number.
- **(b) REAL**: the price has a decimal part (38.50).
- **(c) BOOLEAN**: only two values, TRUE (return) or FALSE.
- **(d) CHAR**: a single character.`,
        },
        {
          id: "o-computer-science-8-2",
          part: "8.1",
          paper: "P2",
          cmd: "Write",
          marks: 4,
          stem: null,
          q: "Write pseudocode that:\n- inputs a student's full name\n- outputs the number of characters in the name\n- outputs the first three characters of the name in upper case.",
          scheme: [
            "1 mark: INPUT of the name into a variable, with a prompt",
            "1 mark: use of LENGTH(Name)",
            "1 mark: use of SUBSTRING(Name, 1, 3)",
            "1 mark: use of UCASE on the substring and both results output",
          ],
          model: `**Understand**: one input (a string), two outputs. Test: "Priya Ramsamy" has 13 characters and the first three in upper case are "PRI".

**Pseudocode**:

~~~
OUTPUT "Enter the student's full name"
INPUT FullName
NameLength ← LENGTH(FullName)
FirstThree ← UCASE(SUBSTRING(FullName, 1, 3))
OUTPUT "Number of characters: ", NameLength
OUTPUT "First three letters: ", FirstThree
~~~

**Check**: "Priya Ramsamy" gives 13 (the space counts as a character) and "PRI".`,
        },
        {
          id: "o-computer-science-8-3",
          part: "8.1",
          paper: "P2",
          cmd: "Write / Explain",
          marks: 5,
          stem: "A taxi in Port Louis charges Rs 30 plus Rs 4 for each kilometre. Students pay half price.",
          q: "(a) Write a function CalcFare that takes the distance in kilometres and whether the passenger is a student, and returns the fare. [4]\n(b) Explain why the variable used to store the fare inside the function should be a local variable. [1]",
          scheme: [
            "(a) 1 mark: function header with two parameters and RETURNS REAL, and ENDFUNCTION",
            "(a) 1 mark: calculates 30 + Distance * 4",
            "(a) 1 mark: halves the fare if the passenger is a student",
            "(a) 1 mark: returns the fare",
            "(b) 1 mark: it only exists inside the function, so it cannot be changed by mistake by other parts of the program / the same name can be used elsewhere / memory is freed when the function ends",
          ],
          model: `**(a)** Understand: inputs are Distance (REAL) and IsStudent (BOOLEAN), the output is the fare. Test: 12.5 km for a student = (30 + 50) ÷ 2 = Rs 40.

~~~
FUNCTION CalcFare(Distance : REAL, IsStudent : BOOLEAN) RETURNS REAL
    DECLARE Fare : REAL          // local variable
    Fare ← 30 + Distance * 4
    IF IsStudent = TRUE THEN
        Fare ← Fare / 2          // students pay half
    ENDIF
    RETURN Fare
ENDFUNCTION
~~~

It is called like this: Cost ← CalcFare(12.5, TRUE), which stores 40.

**(b)** A **local** variable only exists **inside the function**, so no other part of the program can change it by mistake, and the name Fare can be reused elsewhere.`,
        },
        {
          id: "o-computer-science-8-4",
          part: "8.3",
          paper: "P2",
          cmd: "Write / Explain",
          marks: 5,
          stem: "A library in Rose-Hill stores the names of 20 members in the array Members[1:20].",
          q: "(a) Write pseudocode to store all 20 names in a text file called members.txt. [4]\n(b) Explain why the names are stored in a file instead of only in the array. [1]",
          scheme: [
            "(a) 1 mark: OPENFILE \"members.txt\" FOR WRITE",
            "(a) 1 mark: loop from 1 to 20",
            "(a) 1 mark: WRITEFILE \"members.txt\", Members[Index] inside the loop",
            "(a) 1 mark: CLOSEFILE \"members.txt\" after the loop",
            "(b) 1 mark: data in the array is lost when the program closes; a file stores it permanently so it can be used next time",
          ],
          model: `**(a)** Decompose: open the file for writing, loop through the array writing one name per line, close the file **after** the loop (not inside it).

~~~
OPENFILE "members.txt" FOR WRITE
FOR Index ← 1 TO 20
    WRITEFILE "members.txt", Members[Index]   // one name per line
NEXT Index
CLOSEFILE "members.txt"
~~~

**(b)** The array is stored in RAM, so the names are **lost when the program ends**. A file keeps the data **permanently**, so it can be read again the next time the program runs.`,
        },
        {
          id: "o-computer-science-8-5",
          part: "8.2",
          paper: "P2",
          cmd: "Write a program",
          marks: 15,
          stem: `Chez Anaïs, a café in Flacq, sells 5 types of drink. The program uses these arrays:
- DrinkName[1:5] stores the name of each drink (already filled in)
- Price[1:5] stores the price of each drink in rupees (already filled in)
- Sales[1:5, 1:7] stores how many of each drink were sold on each day of the week (row = drink, column = day)`,
          q: "Write a program that:\n- allows the manager to enter the number of each drink sold on each of the 7 days, storing the values in Sales\n- validates each input: it must be a whole number from 0 to 200\n- calculates the total number sold and the income for each drink for the week\n- outputs the name, total number sold and income for each drink\n- finds and outputs the name of the drink with the highest income\n- finds and outputs the day number with the highest total number of drinks sold.\nYou must use pseudocode or program code and add comments to explain how your code works. All inputs and outputs must contain suitable messages.",
          scheme: [
            "Marked by levels: decide the level from how much of the task works, then the mark within it.",
            "Level 4 (13-15): every requirement met, logic correct and efficient, arrays used correctly with both indexes, all inputs validated, clear comments and meaningful identifiers",
            "Level 3 (9-12): most requirements met with minor errors, e.g. one total or one maximum missing or wrong, some comments",
            "Level 2 (5-8): input and some calculations work, but outputs, validation or the maximums are missing or faulty",
            "Level 1 (1-4): a few relevant statements, e.g. a loop or an input, with little working logic",
            "Indicative content: nested loops for drink and day; prompts naming the drink and day; validation loop for range 0 to 200 and whole number; storing into Sales[Drink, Day]",
            "Indicative content: totals initialised to 0; weekly total per drink; income = total × Price[Drink]; per-day totals",
            "Indicative content: output for each drink with messages; highest income found by comparing and storing the index; highest day found the same way; output with messages",
            "Indicative content: comments explaining each section; meaningful identifiers; correct use of 2210 pseudocode keywords",
          ],
          model: `**Step 1, understand**
- Inputs: 5 drinks × 7 days = 35 numbers, each 0 to 200 and a whole number.
- Outputs: for each drink its name, weekly total and income; the best-earning drink; the busiest day.
- Hand test: if Alouda sells 10 every day at Rs 60, its total is 70 and its income is Rs 4200.

**Step 2, decompose**
1. Nested loop (drink, then day) to input and validate each value into Sales.
2. Loop to add up each drink's row (weekly total) and each day's column (day total); income = total × price.
3. Loop to output each drink's report.
4. Find the index of the highest income (store the index, not just the value, so the name can be output).
5. Find the index of the highest day total.

**Step 3, pseudocode**

~~~
// Chez Anais weekly drinks report
// DrinkName[1:5] and Price[1:5] are already filled in
DECLARE Sales : ARRAY[1:5, 1:7] OF INTEGER
DECLARE WeekTotal : ARRAY[1:5] OF INTEGER
DECLARE Income : ARRAY[1:5] OF REAL
DECLARE DayTotal : ARRAY[1:7] OF INTEGER
DECLARE Drink, Day, BestDrink, BestDay : INTEGER
DECLARE Number : REAL       // REAL so a decimal entry can be caught

// 1. Input and validate the sales for every drink on every day
FOR Drink ← 1 TO 5
    FOR Day ← 1 TO 7
        OUTPUT "How many ", DrinkName[Drink], " were sold on day ", Day, "?"
        INPUT Number
        // must be a whole number from 0 to 200
        WHILE Number < 0 OR Number > 200 OR Number <> ROUND(Number, 0) DO
            OUTPUT "Invalid. Enter a whole number from 0 to 200"
            INPUT Number
        ENDWHILE
        Sales[Drink, Day] ← Number
    NEXT Day
NEXT Drink

// 2. Calculate the totals for each drink and each day
FOR Day ← 1 TO 7
    DayTotal[Day] ← 0
NEXT Day
FOR Drink ← 1 TO 5
    WeekTotal[Drink] ← 0
    FOR Day ← 1 TO 7
        WeekTotal[Drink] ← WeekTotal[Drink] + Sales[Drink, Day]
        DayTotal[Day] ← DayTotal[Day] + Sales[Drink, Day]
    NEXT Day
    Income[Drink] ← WeekTotal[Drink] * Price[Drink]
NEXT Drink

// 3. Output the report for each drink
FOR Drink ← 1 TO 5
    OUTPUT DrinkName[Drink], ": ", WeekTotal[Drink], " sold, income Rs ", ROUND(Income[Drink], 2)
NEXT Drink

// 4. Find the drink with the highest income (store its index)
BestDrink ← 1
FOR Drink ← 2 TO 5
    IF Income[Drink] > Income[BestDrink] THEN
        BestDrink ← Drink
    ENDIF
NEXT Drink
OUTPUT "Drink with the highest income: ", DrinkName[BestDrink]

// 5. Find the day with the most drinks sold
BestDay ← 1
FOR Day ← 2 TO 7
    IF DayTotal[Day] > DayTotal[BestDay] THEN
        BestDay ← Day
    ENDIF
NEXT Day
OUTPUT "Busiest day: day ", BestDay, " with ", DayTotal[BestDay], " drinks sold"
~~~

**Step 4, check with test data**
- Boundary: 200 is accepted, 201 is rejected and asked again; 0 accepted, -1 rejected.
- Invalid: 12.5 is rejected because ROUND(12.5, 0) is not equal to 12.5.
- Hand test from step 1: Alouda's row of seven 10s gives WeekTotal 70 and Income 4200, matching the plan.
- If two drinks tie on income, the first one found is output, because the comparison uses > not >=.`,
        },
      ],
      games: [
        {
          name: "Café Grid Manager",
          idea: "A café's weekly sales sit in a 5 × 7 grid on screen. Students control a cursor using only array references and loop commands.",
          how: "Challenges like 'set every Tuesday to 0', 'total row 3', or 'find the busiest column' must be solved by building a tiny loop from blocks (FOR, IF, Sales[row, col], assignment). The grid animates as the loop runs, so students see a nested loop sweep row by row. Bugs such as swapped indexes visibly fill the wrong cells.",
          teaches: "8.2, 8.1",
        },
        {
          name: "Scenario Sprint",
          idea: "A board game for planning the 15-mark question: teams turn a long task description into a set of requirement cards before writing any code.",
          how: "Teams get a scenario (a bus timetable, a sports day, a shop). They highlight each requirement and turn it into a card with the construct needed (validation loop, totalling, max with index, file write). Cards are placed on a decomposition board, then the team writes pseudocode for one card per round. The other team plays examiner and awards points against the requirement list.",
          teaches: "8.1, 8.2, 8.3",
        },
      ],
    },
    "9": {
      gaps: "The notes never say how to count fields and records from a table, never show how to work out the output of a query step by step, never warn that a primary key must be justified by uniqueness in the given data, and never show COUNT and SUM being combined with WHERE.",
      quick: `**Must-know definitions**
- **Field**: one column, holding one item of data about every record. **Record**: one row, holding all the data about one item.
- **Primary key**: a field that holds a **unique** value for each record, so each record can be identified.
- **Data types** used in 2210 databases: text/alphanumeric, character, Boolean, integer, real, date/time.
- **SQL keywords** you must know: SELECT, FROM, WHERE, ORDER BY (ASC or DESC), SUM, COUNT, AND, OR.

**Common mistakes**
- Counting the header row as a record.
- Choosing a primary key such as Name or Category that **repeats** (or could repeat).
- Making a phone number or ID like "M001" an integer. Use **text**: it has letters or leading zeros and is not used in calculations.
- Writing WHERE Category = Pain without quotes. Text values need quotes; numbers and TRUE/FALSE do not.
- In "give the output" questions, showing fields that were not in the SELECT line, or forgetting the ORDER BY.

**Exam technique**
- Write SQL on separate lines: SELECT, FROM, WHERE, ORDER BY, then end with a semicolon.
- For output questions: (1) find the rows that pass the WHERE, (2) keep only the SELECT fields, (3) sort by ORDER BY. Tick rows on the table as you go.
- SELECT COUNT(field) counts records; SELECT SUM(field) adds a numeric field. Both can use WHERE.`,
      questions: [
        {
          id: "o-computer-science-9-1",
          part: "9",
          paper: "P2",
          cmd: "State / Identify",
          marks: 4,
          stem: MEDICINE_TABLE,
          q: "(a) State the number of fields and the number of records in the table MEDICINE. [2]\n(b) Identify the most suitable primary key and give a reason for your choice. [2]",
          scheme: [
            "(a) 1 mark: 6 fields",
            "(a) 1 mark: 7 records",
            "(b) 1 mark: MedID",
            "(b) 1 mark: it holds a unique value for every record / no two medicines have the same MedID",
          ],
          model: `**(a)** Count the columns: MedID, MedName, Category, Price, StockLevel, NeedsPrescription = **6 fields**. Count the rows below the header: M001 to M007 = **7 records**.

**(b)** **MedID**, because it holds a **unique value for every record**, so each medicine can be identified. Category repeats (Pain, Allergy), so it could not be the key.`,
        },
        {
          id: "o-computer-science-9-2",
          part: "9",
          paper: "P2",
          cmd: "Write",
          marks: 4,
          stem: MEDICINE_TABLE,
          q: "Write an SQL query to show the name and price of all medicines in the Pain category that have a stock level below 50. The results should be shown with the most expensive first.",
          scheme: [
            "1 mark: SELECT MedName, Price",
            "1 mark: FROM MEDICINE",
            "1 mark: WHERE Category = 'Pain' AND StockLevel < 50",
            "1 mark: ORDER BY Price DESC",
          ],
          model: `**Plan**: which fields to show (name, price), which table, which two conditions (both must be true, so AND), which order (most expensive first = descending).

~~~
SELECT MedName, Price
FROM MEDICINE
WHERE Category = 'Pain' AND StockLevel < 50
ORDER BY Price DESC;
~~~

**Check**: Paracetamol is Pain but has 120 in stock, so only Ibuprofen 400mg (Rs 75.00) is shown.`,
        },
        {
          id: "o-computer-science-9-3",
          part: "9",
          paper: "P2",
          cmd: "Give",
          marks: 3,
          stem: MEDICINE_TABLE,
          q: "Give the output from this SQL query:\n\nSELECT MedID, StockLevel\nFROM MEDICINE\nWHERE NeedsPrescription = TRUE\nORDER BY StockLevel;",
          scheme: [
            "1 mark: only the fields MedID and StockLevel shown",
            "1 mark: correct three records: M002, M005, M007 (and no others)",
            "1 mark: in ascending order of StockLevel: M005 8, M002 35, M007 42",
          ],
          model: `Step 1, rows where NeedsPrescription is TRUE: M002, M005, M007.
Step 2, keep only MedID and StockLevel.
Step 3, ORDER BY with no ASC or DESC means **ascending**.

| MedID | StockLevel |
|---|---|
| M005 | 8 |
| M002 | 35 |
| M007 | 42 |`,
        },
        {
          id: "o-computer-science-9-4",
          part: "9",
          paper: "P2",
          cmd: "Write / Give",
          marks: 3,
          stem: MEDICINE_TABLE,
          q: "(a) Write an SQL query to count how many medicines are out of stock (stock level of 0). [2]\n(b) Give the result of this query: SELECT SUM(StockLevel) FROM MEDICINE WHERE Category = 'Allergy'; [1]",
          scheme: [
            "(a) 1 mark: SELECT COUNT(MedID) FROM MEDICINE (accept COUNT(*))",
            "(a) 1 mark: WHERE StockLevel = 0",
            "(b) 1 mark: 60",
          ],
          model: `**(a)**

~~~
SELECT COUNT(MedID)
FROM MEDICINE
WHERE StockLevel = 0;
~~~

This gives 1 (Loratadine 10mg).

**(b)** The Allergy rows are Cetirizine (60) and Loratadine (0), so the sum is **60**.`,
        },
        {
          id: "o-computer-science-9-5",
          part: "9",
          paper: "P2",
          cmd: "Describe",
          marks: 6,
          stem: MEDICINE_TABLE,
          q: "Describe three different validation checks that could be used on fields in the MEDICINE table. For each check, name the field and explain what the check would stop being entered.",
          scheme: [
            "1 mark for a correctly named check on a suitable field, 1 mark for what it stops, max 3 checks (6 marks). Each check must be a different type:",
            "Range check on Price: must be greater than 0 (and below a sensible maximum), stops negative or zero prices",
            "Range check on StockLevel: must be 0 or more, stops negative stock",
            "Type check on StockLevel: must be an integer, stops letters or decimals",
            "Format check on MedID: one letter M followed by 3 digits, stops IDs such as 'X12' or '0001'",
            "Length check on MedID: exactly 4 characters, stops IDs that are too long or short",
            "Presence check on MedName: must not be left blank, stops a medicine being saved with no name",
            "Do not award a check if the field chosen does not suit it",
          ],
          model: `- **Range check** on **Price**: the price must be greater than 0. This stops a negative or zero price being entered by mistake.
- **Format check** on **MedID**: it must be the letter M followed by three digits. This stops IDs like "MED5" or "1234" that break the pattern.
- **Presence check** on **MedName**: the field cannot be left empty. This stops a medicine being saved without a name, which staff would not be able to find.`,
        },
      ],
      games: [
        {
          name: "Pharmacy Query Counter",
          idea: "Customers walk up to a pharmacy counter with requests in plain English, and the student must 'fetch' the answer by writing the SQL.",
          how: "Requests like 'What allergy medicines do you have, cheapest first?' appear. Students build the query from SELECT, FROM, WHERE and ORDER BY tiles; the table on screen highlights the rows their query returns live, so a missing AND or wrong sort is obvious. A reverse round shows a query and they must tick the rows it would return before running it.",
          teaches: "9",
        },
        {
          name: "Key or Clash",
          idea: "Students are database designers for a new Mauritian business and must pick fields, data types, a primary key and validation, then a stream of test records tries to break their design.",
          how: "They design a table for a bus pass, a library or a sports club. Then 10 incoming records arrive, including a duplicate ID, a blank name, a phone number with a leading 0 and a negative price. Each record their design wrongly accepts (or wrongly rejects) costs a life, and they must say which check or data type would have stopped it.",
          teaches: "9",
        },
      ],
    },
    "10": {
      gaps: "The notes never give exam definitions of NAND and NOR in words, never show a full 3-input truth table worked with intermediate columns, never show how to turn a written circuit into an expression, and never warn about NOT applying to a whole bracket.",
      quick: `**Must-know definitions**
- **NAND**: the output is 0 only when all inputs are 1 (it is AND followed by NOT).
- **NOR**: the output is 1 only when all inputs are 0 (it is OR followed by NOT).
- **XOR**: the output is 1 when the inputs are **different**.
- **Truth table**: shows the output for **every** possible combination of inputs. 3 inputs give 8 rows.
- **Logic expression**: the circuit written using AND, OR, NOT, NAND, NOR, XOR and brackets, for example X = (A AND B) OR NOT C.

**Common mistakes**
- Missing rows, or listing inputs in a random order. Always count in binary: 000, 001, 010, 011, 100, 101, 110, 111.
- Mixing up NOT (A AND B) with (NOT A) AND B. NOT before a bracket applies to the **whole bracket**.
- In word problems, mixing up "is not" (needs a NOT gate) with "is 0".
- Drawing gates with the wrong number of inputs: NOT has **one** input; in 2210 the others have two.

**Exam technique**
- Add a working column for each gate output (P, Q...), then work out X from them. It earns marks and stops slips.
- Word problems: underline each condition, write each one as a small bracket, then join them with the AND or OR in the sentence.
- When you describe or draw a circuit, follow the brackets in the expression: innermost brackets first, the final gate last.`,
      questions: [
        {
          id: "o-computer-science-10-1",
          part: "10",
          paper: "P2",
          cmd: "Identify",
          marks: 2,
          stem: null,
          q: "Identify the logic gate described by each statement:\n(a) The output is 1 only when the two inputs are different. [1]\n(b) The output is 1 only when both inputs are 0. [1]",
          scheme: [
            "1 mark: (a) XOR",
            "1 mark: (b) NOR",
          ],
          model: `- **(a) XOR**: 0,1 and 1,0 give 1; 0,0 and 1,1 give 0.
- **(b) NOR**: it is OR followed by NOT, so it gives 1 only when nothing is on (0,0).`,
        },
        {
          id: "o-computer-science-10-2",
          part: "10",
          paper: "P2",
          cmd: "Complete",
          marks: 4,
          stem: null,
          q: "Complete the truth table for the logic expression X = (A AND B) OR NOT C",
          scheme: [
            "4 marks: all 8 output values correct (X = 1, 0, 1, 0, 1, 0, 1, 1 for inputs 000 to 111)",
            "3 marks: 6 or 7 outputs correct",
            "2 marks: 4 or 5 outputs correct",
            "1 mark: 2 or 3 outputs correct",
          ],
          model: `Work out each bracket in its own column first, then combine with OR.

| A | B | C | A AND B | NOT C | X |
|---|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 1 | 1 |
| 0 | 0 | 1 | 0 | 0 | 0 |
| 0 | 1 | 0 | 0 | 1 | 1 |
| 0 | 1 | 1 | 0 | 0 | 0 |
| 1 | 0 | 0 | 0 | 1 | 1 |
| 1 | 0 | 1 | 0 | 0 | 0 |
| 1 | 1 | 0 | 1 | 1 | 1 |
| 1 | 1 | 1 | 1 | 0 | 1 |

Sense check: whenever C is 0, NOT C is 1 so X must be 1. Rows 1, 3, 5 and 7 agree.`,
        },
        {
          id: "o-computer-science-10-3",
          part: "10",
          paper: "P2",
          cmd: "Write / Describe",
          marks: 6,
          stem: "A greenhouse in Pamplemousses has a ventilation fan (X). The fan switches on (X = 1) if:\n- the temperature is too high (T = 1) and the window is not open (W = 0)\nor\n- the humidity is too high (H = 1) and the temperature is too high (T = 1).",
          q: "(a) Write a logic expression for this system. [3]\n(b) Describe the logic circuit for your expression, naming each gate and its inputs. [3]",
          scheme: [
            "(a) 1 mark: T AND NOT W",
            "(a) 1 mark: H AND T",
            "(a) 1 mark: both parts joined with OR: X = (T AND NOT W) OR (H AND T)",
            "(b) 1 mark: a NOT gate with input W",
            "(b) 1 mark: one AND gate with inputs T and NOT W, and a second AND gate with inputs H and T",
            "(b) 1 mark: an OR gate taking the outputs of both AND gates, giving output X",
            "Accept equivalent correct expressions and circuits",
          ],
          model: `**(a)** Turn each condition into a bracket:
- "temperature too high and window not open" -> (T AND NOT W)
- "humidity too high and temperature too high" -> (H AND T)
- The word joining them is "or".

**X = (T AND NOT W) OR (H AND T)**

**(b)**
- Input **W** goes into a **NOT** gate.
- **AND gate 1** has inputs **T** and the output of the NOT gate.
- **AND gate 2** has inputs **H** and **T**.
- The outputs of both AND gates go into an **OR** gate, whose output is **X**.`,
        },
        {
          id: "o-computer-science-10-4",
          part: "10",
          paper: "P2",
          cmd: "Write / Complete",
          marks: 6,
          stem: "A logic circuit has three inputs A, B and C. Inputs A and B go into a NAND gate. Inputs B and C go into an XOR gate. The outputs of the NAND gate and the XOR gate go into a NOR gate, which gives the output X.",
          q: "(a) Write the logic expression for this circuit. [2]\n(b) Complete the truth table for the circuit. [4]",
          scheme: [
            "(a) 1 mark: (A NAND B) and (B XOR C) both correct",
            "(a) 1 mark: joined by NOR: X = (A NAND B) NOR (B XOR C)",
            "(b) 4 marks: all 8 outputs correct (X = 0, 0, 0, 0, 0, 0, 0, 1 for inputs 000 to 111)",
            "(b) 3 marks: 6 or 7 correct; 2 marks: 4 or 5 correct; 1 mark: 2 or 3 correct",
          ],
          model: `**(a)** **X = (A NAND B) NOR (B XOR C)**

**(b)** Let P = A NAND B and Q = B XOR C. NOR gives 1 **only when both P and Q are 0**.

| A | B | C | P | Q | X |
|---|---|---|---|---|---|
| 0 | 0 | 0 | 1 | 0 | 0 |
| 0 | 0 | 1 | 1 | 1 | 0 |
| 0 | 1 | 0 | 1 | 1 | 0 |
| 0 | 1 | 1 | 1 | 0 | 0 |
| 1 | 0 | 0 | 1 | 0 | 0 |
| 1 | 0 | 1 | 1 | 1 | 0 |
| 1 | 1 | 0 | 0 | 1 | 0 |
| 1 | 1 | 1 | 0 | 0 | 1 |

P is 0 only when A and B are both 1 (last two rows). Of those, Q is 0 only when B and C are the same, which is row 111. So X = 1 only for A = 1, B = 1, C = 1.`,
        },
      ],
      games: [
        {
          name: "Water Gate Garden",
          idea: "Logic gates are drawn as water valves in a garden: water (1) flows from taps A, B and C through valves to reach a flower bed X.",
          how: "Each valve type behaves like its gate: an AND valve needs water from both pipes, a NOT valve flips flow, an XOR valve only opens when exactly one pipe has water. Students open and close taps to fill in the truth table row by row, watching the water. Puzzle levels give a target pattern of when the flowers get water and ask them to place valves to match it.",
          teaches: "10",
        },
        {
          name: "Alarm Architect",
          idea: "Students are hired to build alarm and control circuits for Mauritian buildings from a client's written brief.",
          how: "Each brief (a shop alarm, a greenhouse fan, a hotel lift) is written in plain sentences. Students highlight conditions, write the logic expression, then build the circuit from gate tiles. A tester bot then tries every input combination and shows any row where the circuit disagrees with the brief, so students see exactly which sentence they misread.",
          teaches: "10",
        },
      ],
    },
  },
};
