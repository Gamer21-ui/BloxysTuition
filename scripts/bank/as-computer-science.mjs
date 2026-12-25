// AS Level Computer Science 9618 question bank. Fresh questions written in Cambridge style (original, not taken from or copied from past papers).
export default {
  course: "as-computer-science",
  style: "computer-science",
  chapters: {
    "1": {
      gaps: "The notes never give the two's complement range, never show a worked overflow or subtraction, never give a sound file size worked in bytes, and do not say when RLE makes a file bigger.",
      quick: `**Must-know definitions**
- **Two's complement range** for n bits: -2^(n-1) to 2^(n-1) - 1. For 8 bits that is -128 to +127.
- **Overflow**: the result of a calculation is too large to be stored in the number of bits available.
- **Hexadecimal** is used as a shorthand for binary because it is shorter and easier for people to read, so fewer mistakes are made (colour codes, MAC addresses, memory dumps, error codes).
- **Character set**: all the characters a computer can represent, each with a unique binary code.
- **Stereo** sound stores 2 channels, so it is double the size of the same mono recording.

**Common mistakes**
- Mixing kB (1000 bytes) and KiB (1024 bytes). Use the unit the question asks for.
- Writing BCD as pure binary: 59 in BCD is 0101 1001, in binary it is 00111011.
- Saying lossy compression "lowers quality" without saying data is **permanently removed**.
- Forgetting that a real file also has a **header**, so it is bigger than the calculation.

**Exam technique**
- Subtraction in two's complement: turn the second number negative, then **add**.
- Overflow check: two positives giving an MSB of 1 (or two negatives giving an MSB of 0) means overflow.
- File size: write the formula, substitute, then divide by 8, then by 1024 for each step up (KiB, MiB).
- RLE can make a file **larger** when there are few repeated runs, because every single value still needs a count.`,
      questions: [
        {
          id: "as-computer-science-1-1",
          part: "1.1",
          paper: "P1",
          cmd: "Convert",
          marks: 2,
          stem: null,
          q: "Convert the denary number -45 into an 8-bit two's complement binary number. Show your working.",
          scheme: [
            "1 mark: correct positive binary for 45: 00101101",
            "1 mark: correct two's complement answer: 11010011",
            "Accept the method 'flip the bits and add 1' or the method -128 + 83",
          ],
          model: `Method: write +45 in binary, then flip every bit and add 1.

+45 = 32 + 8 + 4 + 1 = **00101101**
Flip the bits: 11010010
Add 1: **11010011**

Check: -128 + 64 + 16 + 2 + 1 = -128 + 83 = **-45**. Correct.`,
        },
        {
          id: "as-computer-science-1-2",
          part: "1.1",
          paper: "P1",
          cmd: "Explain",
          marks: 3,
          stem: null,
          q: "Add the two 8-bit two's complement numbers 01011010 and 01000111. Give the 8-bit result and explain what has happened.",
          scheme: [
            "1 mark: correct result 10100001",
            "1 mark: the result reads as a negative number (-95) / MSB is 1",
            "1 mark: overflow has occurred, because the true answer (161) is larger than +127, the largest value 8-bit two's complement can store / two positive numbers have given a negative result",
          ],
          model: `Working (column by column, carrying 1s):

      01011010   (+90)
    + 01000111   (+71)
      --------
      10100001

Result: **10100001**.

What happened: the MSB of the result is 1, so in two's complement it reads as -128 + 33 = **-95**. Adding two positive numbers has given a negative answer. This is **overflow**: the correct answer, 161, is bigger than **+127**, the largest number 8-bit two's complement can hold, so it cannot be stored in the available bits.`,
        },
        {
          id: "as-computer-science-1-3",
          part: "1.2",
          paper: "P1",
          cmd: "Calculate",
          marks: 3,
          stem: "Kavish takes photographs for a bakery in Port Louis. Each photograph is a bitmap of 2048 pixels wide by 1024 pixels high, with a colour depth of 24 bits.",
          q: "Calculate the file size of one photograph in mebibytes (MiB). Ignore the file header. Show your working.",
          scheme: [
            "1 mark: number of pixels: 2048 x 1024 (= 2 097 152 / 2^21)",
            "1 mark: multiply by 24 bits and divide by 8 (= 6 291 456 bytes)",
            "1 mark: divide by 1024 x 1024 to get 6 MiB",
            "Correct answer with no working: 1 mark only",
          ],
          model: `Formula: file size = width x height x colour depth (bits).

1. Pixels: 2048 x 1024 = 2^11 x 2^10 = 2^21 pixels
2. Bits: 2^21 x 24 bits. 24 bits = 3 bytes, so bytes = 2^21 x 3 = 6 291 456 bytes
3. MiB: 1 MiB = 2^20 bytes, so 2^21 x 3 / 2^20 = 2 x 3 = **6 MiB**

Tip: with no calculator, write the dimensions as powers of 2 and the division becomes easy.`,
        },
        {
          id: "as-computer-science-1-4",
          part: "1.2",
          paper: "P1",
          cmd: "Explain",
          marks: 3,
          stem: "Kavish takes photographs for a bakery in Port Louis. Each photograph is a bitmap of 2048 pixels wide by 1024 pixels high, with a colour depth of 24 bits.",
          q: "The bakery also needs a logo that will be printed on small paper bags and on a large shop sign. Explain why the logo should be a vector graphic rather than a bitmap.",
          scheme: [
            "1 mark: a vector graphic is stored as drawing objects with properties (e.g. coordinates, line colour, fill) in a drawing list",
            "1 mark: it can be scaled/resized without losing quality / without becoming pixelated, because the shapes are recalculated",
            "1 mark: the same file works for both the small bag and the large sign / file size does not grow with the printed size",
            "1 mark: a logo is made of simple shapes and flat colours, which suit vectors (a bitmap would pixelate when enlarged)",
            "Max 3",
          ],
          model: `- A vector graphic is stored as a **drawing list** of **drawing objects** (shapes) with **properties** such as coordinates, line colour and fill colour.
- When it is resized, the shapes are **recalculated** from these properties, so it can be **scaled without losing quality**. A bitmap enlarged for the shop sign would become **pixelated**.
- The **same file** can be used for the small paper bag and the large sign, and its file size does not depend on how big it is printed.`,
        },
        {
          id: "as-computer-science-1-5",
          part: "1.2, 1.3",
          paper: "P1",
          cmd: "Describe",
          marks: 6,
          stem: "The bakery website plays a 60-second mono advert. It is recorded with a sampling rate of 8000 Hz and a sampling resolution of 16 bits.",
          q: "(a) Calculate the file size of the advert in kilobytes (kB). Show your working. [3]\n(b) The web designer wants the advert to load quickly. Describe how the advert could be compressed and justify your choice of compression type. [3]",
          scheme: [
            "(a) 1 mark: 8000 x 16 x 60 (= 7 680 000 bits)",
            "(a) 1 mark: divide by 8 (= 960 000 bytes)",
            "(a) 1 mark: divide by 1000 = 960 kB",
            "(b) 1 mark: lossy compression chosen",
            "(b) 1 mark: e.g. perceptual coding removes sounds humans cannot hear / quieter sounds masked by louder ones / reduce sampling rate or resolution",
            "(b) 1 mark: justification: data removed permanently but listener will not notice the difference / much smaller file so it streams/loads faster / an advert does not need to be restored exactly",
          ],
          model: `**(a)** Formula: file size = sampling rate x sampling resolution x length.

- Bits: 8000 x 16 x 60 = 7 680 000 bits
- Bytes: 7 680 000 / 8 = 960 000 bytes
- kB: 960 000 / 1000 = **960 kB**

**(b)**
- Use **lossy** compression.
- **Perceptual coding** removes sounds that the human ear cannot hear, such as frequencies outside human hearing or quiet sounds masked by louder ones. The sampling resolution could also be reduced.
- Justification: this data is **permanently removed**, but a listener will not notice the difference in an advert, and the file becomes **much smaller** than lossless compression would make it, so it **loads faster**. The advert never needs to be restored to the exact original, so lossless is not needed.`,
        },
      ],
      games: [
        {
          name: "Overflow Lift",
          idea: "A lift in an 8-floor building can only show floors -128 to +127 on an 8-bit display. Students add two's complement 'floor changes' and must spot when the lift display wraps round.",
          how: "Each round shows two 8-bit numbers as lift buttons. Students type the 8-bit sum. If the true answer is outside -128 to +127 they must press the red Overflow button instead of riding the lift. Points for correct sums, double points for catching overflow.",
          teaches: "1.1",
        },
        {
          name: "Pixel Budget",
          idea: "A shop owner has a fixed storage budget and must choose resolution and colour depth for product photos so they all fit.",
          how: "Sliders change width, height and colour depth while a storage bar fills up. Students must predict the file size in KiB before the bar reveals it, then pick lossy or lossless compression for each file type (photo, menu text, logo) and see the result.",
          teaches: "1.2, 1.3",
        },
      ],
    },
    "2": {
      gaps: "The notes skip bit streaming (real-time vs on-demand, buffering, bit rate), thin vs thick clients, the steps of a DNS lookup and the private IPv4 ranges.",
      quick: `**Must-know definitions**
- **Bit streaming**: data is sent as a continuous sequence of bits and played as it arrives, without downloading the whole file first.
- **Real-time streaming**: an event is encoded and sent live as it happens. **On-demand streaming**: a stored file is streamed whenever the user asks for it.
- **Buffer**: memory that temporarily stores data so playback continues smoothly while new data arrives.
- **Thin client**: relies on the server for processing and storage. **Thick client**: does much of its own processing and storage.
- **Private IPv4 ranges**: 10.x.x.x, 172.16.x.x to 172.31.x.x, 192.168.x.x. These are not routed on the internet.

**Common mistakes**
- Saying a switch "sends data to all devices". That is a hub. A switch sends a frame only to the device with the matching MAC address.
- Mixing up router and modem: a router forwards packets between networks using IP addresses; a modem converts between digital and analogue signals.
- Writing that IPv6 has "more numbers". Say: 128-bit addresses, so far more unique addresses.

**Exam technique**
- For "describe" questions on CSMA/CD or DNS, give the steps **in order**, one mark per step.
- Streaming answers score with: bit rate vs bandwidth, buffer fills before playback starts, playback pauses if the buffer empties.
- Always link a topology choice to the scenario (cost, reliability, a single point of failure).`,
      questions: [
        {
          id: "as-computer-science-2-1",
          part: "2.1",
          paper: "P1",
          cmd: "Explain",
          marks: 2,
          stem: null,
          q: "Explain the difference between the internet and the World Wide Web (WWW).",
          scheme: [
            "1 mark: the internet is the global network of interconnected networks / the hardware and infrastructure",
            "1 mark: the WWW is the collection of web pages/websites/resources accessed using the internet (via HTTP/browsers)",
          ],
          model: `- The **internet** is the global **network of interconnected networks**: the physical infrastructure (cables, routers) that carries data.
- The **WWW** is a **collection of web pages and resources** that are accessed **using the internet**, through a web browser and HTTP(S).`,
        },
        {
          id: "as-computer-science-2-2",
          part: "2.1",
          paper: "P1",
          cmd: "Explain",
          marks: 4,
          stem: "Ravi runs a gaming cafe in Rose-Hill. His 12 computers are connected by cables to a switch in a star topology. A router connects the cafe network to the internet.",
          q: "Explain the role of the switch and the role of the router in Ravi's network.",
          scheme: [
            "Switch, max 2: connects the devices in the LAN / receives a frame and reads the destination MAC address / sends the frame only to the device it is meant for (not to all devices)",
            "Router, max 2: connects the cafe LAN to another network (the internet / ISP) / reads the destination IP address of a packet / forwards packets towards their destination by the best route / can assign private IP addresses / NAT",
          ],
          model: `**Switch**
- Connects the 12 computers together in the **LAN** (the centre of the star).
- Reads the **destination MAC address** of each frame and sends it **only to the computer it is meant for**, not to every computer.

**Router**
- Connects the cafe's LAN to **another network**, the internet, through the ISP.
- Reads the **destination IP address** of each packet and **forwards** it towards its destination.`,
        },
        {
          id: "as-computer-science-2-3",
          part: "2.1",
          paper: "P1",
          cmd: "Describe",
          marks: 4,
          stem: null,
          q: "Describe how CSMA/CD is used to manage the sending of data on a shared Ethernet network.",
          scheme: [
            "1 mark: a device listens to check whether the medium/channel is idle (carrier sense) before transmitting",
            "1 mark: if it is idle the device starts transmitting (if busy it waits)",
            "1 mark: it keeps listening while transmitting to detect a collision",
            "1 mark: if a collision is detected, transmission stops and a jam signal is sent",
            "1 mark: each device waits a random time before trying again",
            "Max 4",
          ],
          model: `1. The device **listens** to the shared medium to check whether it is **idle** (carrier sense). If it is busy, it waits.
2. When the medium is idle, the device **starts transmitting**.
3. It **keeps listening** while transmitting so it can **detect a collision** (two devices sending at once).
4. If a collision is detected, it **stops** and sends a **jam signal** so all devices know.
5. Each device waits a **random time** before trying again, so they are unlikely to collide a second time.`,
        },
        {
          id: "as-computer-science-2-4",
          part: "2.1",
          paper: "P1",
          cmd: "Describe",
          marks: 4,
          stem: "A customer in Ravi's cafe types the URL of a game shop website into a web browser.",
          q: "Describe how the Domain Name Service (DNS) is used to display the web page.",
          scheme: [
            "1 mark: the browser sends the domain name (from the URL) to a DNS server",
            "1 mark: the DNS server looks up the domain name in its records/cache to find the matching IP address",
            "1 mark: if not found it passes the request to another (higher level) DNS server",
            "1 mark: the IP address is returned to the browser",
            "1 mark: the browser sends a request to the web server at that IP address, which returns the web page",
            "Max 4",
          ],
          model: `1. The browser takes the **domain name** from the URL and sends it to a **DNS server**.
2. The DNS server searches its records/cache for the **matching IP address**.
3. If it does not have it, the request is passed on to **another DNS server** higher up the hierarchy until the address is found.
4. The **IP address is returned** to the browser.
5. The browser sends a request to the **web server at that IP address**, which sends back the web page to be displayed.`,
        },
        {
          id: "as-computer-science-2-5",
          part: "2.1",
          paper: "P1",
          cmd: "Explain",
          marks: 6,
          stem: "Ravi wants to show football matches on a big screen as they happen, and also let customers watch old matches from an online library.",
          q: "(a) State the type of streaming used for each of Ravi's two uses. [2]\n(b) Explain how bit streaming and buffering allow the video to play smoothly, and what happens if the network connection is slow. [4]",
          scheme: [
            "(a) 1 mark: live matches = real-time streaming",
            "(a) 1 mark: old matches from a library = on-demand streaming",
            "(b) 1 mark: video is sent as a continuous stream of bits and played as it arrives (no need to download the whole file)",
            "(b) 1 mark: incoming data is stored in a buffer before it is played",
            "(b) 1 mark: playback starts when enough data is in the buffer, and data is taken from the buffer while more arrives",
            "(b) 1 mark: the bit rate of the video must be less than or equal to the available bandwidth",
            "(b) 1 mark: if the connection is slow the buffer empties faster than it fills, so playback pauses/buffers / quality is lowered",
            "(b) Max 4",
          ],
          model: `**(a)**
- Live matches: **real-time** streaming.
- Old matches: **on-demand** streaming.

**(b)**
- The video is sent as a **continuous stream of bits** and played **as it arrives**, so Ravi does not wait for the whole file to download.
- Arriving data is first stored in a **buffer**. Playback only starts once the buffer holds enough data, and the player then reads from the buffer while new data keeps filling it.
- This works smoothly only if the **bandwidth** is at least the **bit rate** of the video.
- If the connection is slow, the buffer **empties faster than it fills**, so the video **pauses** to refill, or the service switches to a lower quality (lower bit rate) stream.`,
        },
      ],
      games: [
        {
          name: "Packet Courier",
          idea: "Students play a router in a map of Mauritian towns, each a network with its own IP range. Packets arrive and must be forwarded by reading the destination IP, not the name on the parcel.",
          how: "Packets drop onto a conveyor showing a destination IP. The player drags each one to the correct exit link. Private addresses (192.168.x.x) must be rejected at the internet exit. Speed increases each level; a mistake sends the packet the wrong way and costs time.",
          teaches: "2.1 (routers, IPv4, public vs private)",
        },
        {
          name: "Buffer Bucket",
          idea: "A bucket (the buffer) is filled by a pipe whose flow is the bandwidth and drained by a tap whose flow is the video bit rate.",
          how: "Students choose a video quality and when to press Play. A random network wobble changes the pipe flow. If the bucket empties, the video freezes. They win by keeping the film running for 60 seconds, learning why you wait for the buffer and why bit rate must fit bandwidth.",
          teaches: "2.1 (bit streaming, buffering, bandwidth vs bit rate)",
        },
      ],
    },
    "3": {
      gaps: "The notes do not explain buffers, do not give the reasons SRAM is used for cache, never show how a monitoring vs a control system uses feedback, and give no method for writing a logic expression from a word statement.",
      quick: `**Must-know definitions**
- **Buffer**: a temporary area of memory that holds data being transferred between devices that work at different speeds (e.g. a printer buffer).
- **Monitoring system**: sensors read values and the system reports or warns, but does not change anything. **Control system**: uses the readings to switch **actuators**, and the result is fed back as new readings (**feedback**).
- **SRAM** is used for cache because it is **faster** and needs **no refreshing**. **DRAM** is used for main memory because it is **cheaper** and has a **higher density** (more memory per chip).
- **EEPROM** can be erased and rewritten electrically without removing it from the computer.

**Common mistakes**
- Saying a sensor "controls" something. A sensor only measures; the microprocessor decides; the actuator acts.
- Missing rows in truth tables. 3 inputs = 8 rows, in binary counting order 000 to 111.
- Using a NOR gate where the statement says "exclusive". XOR means one or the other but **not both**.

**Exam technique**
- Logic statements: underline each condition, give it a letter, then write the expression with brackets, e.g. X = (A AND B) OR C.
- Fill truth tables with working columns for brackets, then the output.
- Describe devices as numbered steps in order: that is how marks are given.`,
      questions: [
        {
          id: "as-computer-science-3-1",
          part: "3.1",
          paper: "P1",
          cmd: "Give",
          marks: 2,
          stem: null,
          q: "Give two differences between Static RAM (SRAM) and Dynamic RAM (DRAM).",
          scheme: [
            "1 mark per difference, max 2:",
            "SRAM does not need refreshing, DRAM must be refreshed regularly",
            "SRAM uses flip-flops, DRAM uses capacitors (and transistors)",
            "SRAM has faster access times than DRAM",
            "DRAM is cheaper per bit / has higher storage density than SRAM",
            "SRAM is used for cache, DRAM for main memory",
          ],
          model: `1. SRAM **does not need refreshing**, but DRAM must be **refreshed** constantly because its capacitors leak charge.
2. SRAM is **faster** to access, but DRAM is **cheaper** and stores more data per chip, so SRAM is used for **cache** and DRAM for **main memory**.`,
        },
        {
          id: "as-computer-science-3-2",
          part: "3.1",
          paper: "P1",
          cmd: "Describe",
          marks: 4,
          stem: null,
          q: "Describe how data is written to and read from a magnetic hard disk drive.",
          scheme: [
            "1 mark: data stored on platters coated with a magnetic material",
            "1 mark: the platters spin (at high speed) on a spindle",
            "1 mark: read/write heads on an actuator arm move across the surface to the correct track/sector",
            "1 mark: writing: the head magnetises areas of the surface in one of two directions to represent 1 and 0",
            "1 mark: reading: the head detects the direction of magnetisation of each area",
            "1 mark: data is stored in concentric tracks divided into sectors",
            "Max 4",
          ],
          model: `- Data is stored on **platters** coated in a **magnetic material**, divided into concentric **tracks** and **sectors**.
- The platters **spin** at high speed and an **actuator arm** moves the **read/write head** to the correct track.
- **Writing**: the head **magnetises** tiny areas of the surface in one of **two directions**, one for 1 and one for 0.
- **Reading**: the head **detects the direction** of magnetisation of each area as it passes underneath and converts it back to bits.`,
        },
        {
          id: "as-computer-science-3-3",
          part: "3.1",
          paper: "P1",
          cmd: "Explain",
          marks: 6,
          stem: "An anthurium farm in Curepipe uses a computer system to keep its greenhouse temperature between 22 and 26 degrees Celsius. It has a heater and a window motor that can open or close a vent.",
          q: "Explain how the system uses sensors, a microprocessor and actuators to keep the temperature in the required range.",
          scheme: [
            "1 mark: a temperature sensor measures the temperature (continuously / at regular intervals)",
            "1 mark: the analogue reading is converted to digital (ADC) and sent to the microprocessor",
            "1 mark: the microprocessor compares the reading with the stored values 22 and 26",
            "1 mark: if below 22 the microprocessor sends a signal to switch the heater on / close the vent",
            "1 mark: if above 26 it sends a signal to the actuator/motor to open the vent / switch the heater off",
            "1 mark: signals to actuators may need converting digital to analogue (DAC)",
            "1 mark: the process repeats continuously / feedback: the new temperature is read again so the outputs affect the inputs",
            "Max 6",
          ],
          model: `1. A **temperature sensor** in the greenhouse takes readings at regular intervals.
2. The analogue reading is converted to digital by an **ADC** and sent to the **microprocessor**.
3. The microprocessor **compares** the reading with the stored limits, **22** and **26**.
4. If it is **below 22**, it sends a signal to switch the **heater on** and to the **motor (actuator)** to **close the vent**.
5. If it is **above 26**, it switches the **heater off** and signals the motor to **open the vent**.
6. The changed temperature is measured again on the next reading: this is **feedback**, so the outputs affect the next inputs, and the loop **repeats continuously**.`,
        },
        {
          id: "as-computer-science-3-4",
          part: "3.2",
          paper: "P1",
          cmd: "Write",
          marks: 4,
          stem: "A shop alarm, X, sounds when the door is open (A = 1) and the system is armed (B = 1), or when smoke is detected (C = 1).",
          q: "(a) Write the logic expression for X. [1]\n(b) Complete the truth table for X for all combinations of A, B and C. [3]",
          scheme: [
            "(a) 1 mark: X = (A AND B) OR C",
            "(b) 3 marks for all 8 rows correct, 2 marks for 6 or 7 correct, 1 mark for 4 or 5 correct",
            "Outputs in order 000 to 111: 0, 1, 0, 1, 0, 1, 1, 1",
          ],
          model: `**(a)** Each condition gets a letter: "door open AND armed" is A AND B, "or smoke" adds OR C.

**X = (A AND B) OR C**

**(b)** Add a working column for A AND B, then OR it with C.

| A | B | C | A AND B | X |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 0 | 1 |
| 0 | 1 | 0 | 0 | 0 |
| 0 | 1 | 1 | 0 | 1 |
| 1 | 0 | 0 | 0 | 0 |
| 1 | 0 | 1 | 0 | 1 |
| 1 | 1 | 0 | 1 | 1 |
| 1 | 1 | 1 | 1 | 1 |`,
        },
        {
          id: "as-computer-science-3-5",
          part: "3.2",
          paper: "P1",
          cmd: "Complete",
          marks: 4,
          stem: null,
          q: "A logic circuit is represented by the expression X = (NOT (A OR B)) XOR C. Complete the truth table for X.",
          scheme: [
            "Working column NOT (A OR B) is 1 only when A = 0 and B = 0",
            "4 marks for all 8 output rows correct, 3 marks for 6 or 7, 2 marks for 4 or 5, 1 mark for 2 or 3",
            "Outputs in order 000 to 111: 1, 0, 0, 1, 0, 1, 0, 1",
          ],
          model: `Work from the inside of the brackets outwards.

1. A OR B is 1 unless both are 0.
2. NOT (A OR B) is therefore 1 **only** when A = 0 and B = 0.
3. XOR with C: the output is 1 when the two inputs are **different**.

| A | B | C | NOT (A OR B) | X |
|---|---|---|---|---|
| 0 | 0 | 0 | 1 | 1 |
| 0 | 0 | 1 | 1 | 0 |
| 0 | 1 | 0 | 0 | 0 |
| 0 | 1 | 1 | 0 | 1 |
| 1 | 0 | 0 | 0 | 0 |
| 1 | 0 | 1 | 0 | 1 |
| 1 | 1 | 0 | 0 | 0 |
| 1 | 1 | 1 | 0 | 1 |`,
        },
      ],
      games: [
        {
          name: "Greenhouse Keeper",
          idea: "Students wire up a virtual greenhouse: choose the right sensor, set the microprocessor rule, and pick the actuator, then watch the temperature graph respond with feedback.",
          how: "Drag a sensor, a rule card (IF temp < 22 THEN heater ON) and an actuator into slots. Press Run and the day's weather changes the temperature. Wrong parts (e.g. a light sensor) make the plants wilt. A monitoring-only mode shows warnings but no change, so students feel the difference between monitoring and control.",
          teaches: "3.1 (sensors, actuators, feedback, monitoring vs control)",
        },
        {
          name: "Gate Locksmith",
          idea: "Each level is a locked door with a word rule ('opens if the key is turned and the alarm is off, or the manager card is used'). Students build the logic circuit that opens it.",
          how: "Gates are dragged from a toolbox (NOT, AND, OR, NAND, NOR, XOR) and wired between input switches and the lock. The game tests every input combination and shows the truth table row that fails. Bonus stars for using the fewest gates.",
          teaches: "3.2 (logic gates, expressions from statements, truth tables)",
        },
      ],
    },
    "4": {
      gaps: "The notes miss ports (USB, HDMI, VGA), how address bus width sets the number of addressable locations, the full step-by-step handling of an interrupt, and the exact syntax of the Cambridge instruction set (IN, OUT, CMP #n, JPE, JPN, LSL, LSR, B and & prefixes).",
      quick: `**Must-know definitions**
- **Address bus**: unidirectional, carries addresses from the CPU to memory. With n lines it can address **2^n** locations.
- **Data bus**: bidirectional, carries data and instructions. A wider data bus moves more bits per transfer.
- **Control bus**: bidirectional, carries control and timing signals (e.g. memory read, memory write, clock, interrupt request).
- **Ports**: USB (many peripheral types, also supplies power), HDMI (digital video and audio), VGA (analogue video only).
- **Interrupt**: a signal from a device or program asking the processor for attention. Sources include hardware (printer out of paper), software (division by zero), timer and user (key press).

**Common mistakes**
- Writing "MAR holds the data". MAR holds an **address**; MDR holds the **data** or instruction.
- Saying "more cores always doubles speed". Not all programs can be split into parallel tasks.
- Mixing up LDM and LDD: LDM #n loads the **number** n; LDD n loads the **contents of address** n.

**Exam technique**
- RTN: square brackets mean "contents of". MDR ← [[MAR]] means "the contents of the address held in MAR".
- Assembly trace tables: write a new row only when a value **changes**, and follow every jump carefully.
- Numbers in the Cambridge instruction set: #n denary, Bn binary, &n hexadecimal.`,
      questions: [
        {
          id: "as-computer-science-4-1",
          part: "4.1",
          paper: "P1",
          cmd: "Describe",
          marks: 4,
          stem: null,
          q: "Describe the fetch stage of the fetch-execute cycle. You may use register transfer notation.",
          scheme: [
            "1 mark: the address in the PC is copied to the MAR (MAR ← [PC])",
            "1 mark: the PC is incremented (PC ← [PC] + 1)",
            "1 mark: the instruction at the address in the MAR is copied into the MDR, using the address and data buses (MDR ← [[MAR]])",
            "1 mark: the contents of the MDR are copied into the CIR (CIR ← [MDR])",
          ],
          model: `1. **MAR ← [PC]**: the address of the next instruction is copied from the **PC** to the **MAR**.
2. **PC ← [PC] + 1**: the PC is **incremented** so it points to the following instruction.
3. **MDR ← [[MAR]]**: the address is sent along the **address bus**, and the instruction stored at that address is copied along the **data bus** into the **MDR**.
4. **CIR ← [MDR]**: the instruction is copied into the **CIR**, ready to be decoded.`,
        },
        {
          id: "as-computer-science-4-2",
          part: "4.1",
          paper: "P1",
          cmd: "Explain",
          marks: 4,
          stem: null,
          q: "Explain how two factors can affect the performance of a computer system.",
          scheme: [
            "1 mark for the factor, 1 mark for the explanation, max 2 factors:",
            "Clock speed: a higher clock speed means more fetch-execute cycles per second",
            "Number of cores: each core can process instructions at the same time (in parallel), so more work is done if the program can be split",
            "Cache size: larger cache holds more frequently used instructions/data, so fewer slower accesses to main memory",
            "Data bus width: a wider data bus transfers more bits in each operation",
            "Address bus width: a wider address bus can address more memory locations",
          ],
          model: `- **Clock speed**: a higher clock speed means **more fetch-execute cycles per second**, so instructions are processed faster.
- **Cache size**: a larger cache can hold **more frequently used instructions and data** close to the processor, so it needs **fewer accesses to slower main memory**.`,
        },
        {
          id: "as-computer-science-4-3",
          part: "4.1",
          paper: "P1",
          cmd: "Describe",
          marks: 5,
          stem: "While a user is typing a report, the printer runs out of paper and sends an interrupt.",
          q: "Describe how the processor handles this interrupt.",
          scheme: [
            "1 mark: the processor checks for interrupts at the end of each fetch-execute cycle",
            "1 mark: the priority of the interrupt is compared with the current task / handled if higher priority",
            "1 mark: the contents of the registers (including the PC) are saved, e.g. on a stack",
            "1 mark: the address of the correct Interrupt Service Routine (ISR) is loaded into the PC",
            "1 mark: the ISR is executed (e.g. displays 'printer out of paper')",
            "1 mark: the saved register contents are restored and the original task continues",
            "Max 5",
          ],
          model: `1. At the **end of each fetch-execute cycle**, the processor **checks** whether an interrupt has been received.
2. The interrupt's **priority** is compared with the current task. The printer interrupt is handled if it has a **higher priority**.
3. The current contents of the **registers**, including the **PC**, are **saved on a stack** so the report can be resumed later.
4. The address of the **Interrupt Service Routine (ISR)** for this interrupt is loaded into the **PC**.
5. The **ISR runs**, for example showing an "out of paper" message.
6. The saved register values are **restored** from the stack and the processor **carries on** with the user's task.`,
        },
        {
          id: "as-computer-science-4-4",
          part: "4.2",
          paper: "P1",
          cmd: "Complete",
          marks: 6,
          stem: `Part of the processor's instruction set:

| Instruction | Explanation |
|---|---|
| LDM #n | Load the number n into ACC |
| LDD <address> | Load the contents of the given address into ACC |
| STO <address> | Store the contents of ACC at the given address |
| ADD <address> | Add the contents of the given address to ACC |
| DEC ACC | Subtract 1 from ACC |
| CMP #n | Compare the contents of ACC with the number n |
| JPN <address> | Following a compare, jump to the address if the compare was False |
| END | Return control to the operating system |

A program is stored in memory:

| Address | Instruction |
|---|---|
| 200 | LDM #0 |
| 201 | STO 302 |
| 202 | LDD 302 |
| 203 | ADD 300 |
| 204 | STO 302 |
| 205 | LDD 301 |
| 206 | DEC ACC |
| 207 | STO 301 |
| 208 | CMP #0 |
| 209 | JPN 202 |
| 210 | END |

Before the program runs, address 300 contains 5, address 301 contains 3 and address 302 contains 0.`,
          q: "(a) Trace the program. Use a trace table with the columns: Instruction address, ACC, 300, 301, 302. [5]\n(b) State the purpose of the program. [1]",
          scheme: [
            "(a) 1 mark: 302 set to 0 and first total 5 stored in 302",
            "(a) 1 mark: 301 decremented to 2 and jump back to 202",
            "(a) 1 mark: 302 becomes 10 and 301 becomes 1",
            "(a) 1 mark: 302 becomes 15 and 301 becomes 0",
            "(a) 1 mark: no jump after the final compare, program ends at 210 with 302 = 15",
            "(b) 1 mark: multiplies the value in 300 by the value in 301 (by repeated addition) and stores the result in 302",
          ],
          model: `**Thinking first:** 302 is a running total. Each loop adds [300] to it, then counts 301 down by 1. The loop stops when 301 reaches 0.

**(a)** (only changed values are written)

| Address | ACC | 300 | 301 | 302 |
|---|---|---|---|---|
| | | 5 | 3 | 0 |
| 200 | 0 | | | |
| 201 | | | | 0 |
| 202 | 0 | | | |
| 203 | 5 | | | |
| 204 | | | | 5 |
| 205 | 3 | | | |
| 206 | 2 | | | |
| 207 | | | 2 | |
| 208, 209 | | | | |
| 202 | 5 | | | |
| 203 | 10 | | | |
| 204 | | | | 10 |
| 205 | 2 | | | |
| 206 | 1 | | | |
| 207 | | | 1 | |
| 208, 209 | | | | |
| 202 | 10 | | | |
| 203 | 15 | | | |
| 204 | | | | 15 |
| 205 | 1 | | | |
| 206 | 0 | | | |
| 207 | | | 0 | |
| 208, 209 | | | | |
| 210 | | | | |

At 208 the first two times, ACC is 2 then 1, so the compare with 0 is False and JPN jumps back to 202. The third time ACC is 0, the compare is True, so there is no jump and the program reaches END.

**(b)** It **multiplies** the value at address 300 by the value at address 301 using **repeated addition**, and stores the result (15) at address **302**.`,
        },
        {
          id: "as-computer-science-4-5",
          part: "4.3",
          paper: "P1",
          cmd: "Write",
          marks: 4,
          stem: "A smart home in Moka stores the on/off state of 8 lights in one byte at address 500. A 1 means the light is on. The bit with place value 8 controls the kitchen light.",
          q: "(a) Write assembly language instructions to switch on the kitchen light without changing any other light. Use LDD, STO and one bitwise instruction with a binary mask. [3]\n(b) The value 00010110 is logically shifted left by 2 places (LSL #2). Give the result and explain its effect on the denary value. [1]",
          scheme: [
            "(a) 1 mark: LDD 500",
            "(a) 1 mark: OR B00001000",
            "(a) 1 mark: STO 500",
            "(b) 1 mark: 01011000; the value is multiplied by 4 (22 becomes 88)",
          ],
          model: `**(a)** To **set** one bit to 1 and leave the rest alone, use **OR** with a mask that has a 1 only in that position (place value 8).

    LDD 500         // load the light states into ACC
    OR B00001000    // set the kitchen bit to 1, others unchanged
    STO 500         // store the new states

Why OR: x OR 0 = x (unchanged), x OR 1 = 1 (switched on).

**(b)** 00010110 shifted left 2 places gives **01011000**. Each left shift multiplies by 2, so two shifts multiply by **4**: 22 becomes **88**.`,
        },
      ],
      games: [
        {
          name: "Fetch Relay",
          idea: "Each student (or on-screen token) is a register: PC, MAR, MDR, CIR, ACC. Values must be passed along the right bus in the right order to run a tiny program.",
          how: "Cards show addresses and instructions in memory. Players drag values between register boxes along address, data or control bus lanes. The game checks the order against RTN (MAR ← [PC] first). A random interrupt card appears mid-cycle and players must save registers to the stack before running the ISR.",
          teaches: "4.1 (registers, buses, fetch-execute cycle, interrupts)",
        },
        {
          name: "Mask Locksmith",
          idea: "A vault door has 8 switches. Each level asks for a target pattern using only one AND, OR or XOR mask on the current pattern.",
          how: "The current byte and target byte are shown. Players build the mask bit by bit and pick the operation. Wrong choices show which bits were damaged. Later levels add LSL and LSR to multiply or divide the vault code.",
          teaches: "4.3 (masks, shifts), 4.2 (instruction format)",
        },
      ],
    },
    "5": {
      gaps: "The notes list OS tasks by name only, without saying what each actually does, and never cover the drawbacks of a DLL or why a program might be interpreted during development but compiled for release.",
      quick: `**Must-know definitions**
- **Memory management**: allocates memory to programs, keeps processes apart so one cannot overwrite another, and uses virtual memory (paging) when RAM is full.
- **Process management**: schedules processes so the CPU is shared, and handles interrupts and priorities (multitasking).
- **File management**: names, stores and organises files in folders, and controls access permissions.
- **Hardware management**: communicates with peripherals using **device drivers**, and handles input/output and buffers.
- **Dynamic Link Library (DLL)**: library code loaded and linked when the program **runs**, not copied into the executable.

**Common mistakes**
- Saying "a compiler finds all errors". It reports **syntax** errors; logic errors still need testing.
- Saying defragmentation "frees up space". It **rearranges** file fragments so they are **contiguous**, which speeds up access. It does not add free space.
- DLL drawback missed: if the DLL is missing, changed or a different version, the program may **crash or fail to run**.

**Exam technique**
- For every utility, give **what it does + why that helps**.
- Compiler vs interpreter questions are about **when**: interpreter while developing (errors shown line by line, quick to test changes), compiler to distribute (fast executable, source code hidden, no translator needed by users).`,
      questions: [
        {
          id: "as-computer-science-5-1",
          part: "5.1",
          paper: "P1",
          cmd: "Describe",
          marks: 4,
          stem: null,
          q: "Describe how an operating system carries out memory management and process management.",
          scheme: [
            "Memory management, max 2: allocates memory to each program/process / keeps track of which memory is free and in use / protects processes so one cannot access another's memory / uses virtual memory or paging when RAM is full / frees memory when a program closes",
            "Process management, max 2: schedules processes to share the processor (multitasking) / decides the order and priority in which processes run / handles interrupts / allocates resources to processes and manages their states (running, ready, blocked)",
          ],
          model: `**Memory management**
- **Allocates** memory to each program and keeps track of which parts are **free** and **in use**.
- **Protects** each process's memory so one program cannot overwrite another, and uses **virtual memory** when RAM is full.

**Process management**
- **Schedules** processes so they share processor time, allowing **multitasking**.
- Uses **priorities** and handles **interrupts** to decide which process runs next.`,
        },
        {
          id: "as-computer-science-5-2",
          part: "5.1",
          paper: "P1",
          cmd: "Explain",
          marks: 3,
          stem: null,
          q: "Explain how disk defragmentation software can improve the performance of a computer with a magnetic hard disk.",
          scheme: [
            "1 mark: over time files are split into fragments stored in non-contiguous sectors / free space becomes scattered",
            "1 mark: defragmentation moves the fragments so each file is stored in contiguous sectors / groups free space together",
            "1 mark: the read/write head moves less to read a file, so files are opened faster",
          ],
          model: `- As files are saved, deleted and edited, a file becomes split into **fragments** stored in **non-contiguous** sectors around the disk.
- Defragmentation **rearranges** the data so each file's parts are stored **contiguously**, and gathers the free space together.
- The **read/write head** then needs to **move less** to read a whole file, so files **load faster**.`,
        },
        {
          id: "as-computer-science-5-3",
          part: "5.1",
          paper: "P1",
          cmd: "Explain",
          marks: 4,
          stem: "A school app uses a Dynamic Link Library (DLL) to draw charts.",
          q: "Explain one benefit and one drawback of using a DLL rather than including the chart code in the app.",
          scheme: [
            "Benefit, max 2: the executable file is smaller / the DLL is loaded into memory only when needed / one copy can be shared by several programs at the same time, saving memory / the DLL can be updated without recompiling the app / code is already written and tested",
            "Drawback, max 2: the app depends on the DLL being present, so it fails if it is missing / if the DLL is updated or replaced with a different version, it may no longer be compatible and the app could crash / the programmer has no control over changes to it",
          ],
          model: `**Benefit**
- The chart code is not copied into the app, so the **executable is smaller**.
- The DLL is only **loaded when it is needed** and **one copy can be shared** by several programs, which **saves memory**.

**Drawback**
- The app **depends on the DLL** being on the computer. If it is **missing or replaced by an incompatible version**, the app may **fail to run or crash**, and the app's programmer has no control over that change.`,
        },
        {
          id: "as-computer-science-5-4",
          part: "5.2",
          paper: "P1",
          cmd: "Explain",
          marks: 4,
          stem: "Leena is writing a high-level program for a fishing co-operative in Mahebourg. She will sell the finished program to other co-operatives.",
          q: "Explain why Leena should use an interpreter while she is developing the program, and a compiler when she distributes it.",
          scheme: [
            "Interpreter, max 2: translates and runs one statement at a time / stops at the error line so it is easier to find and fix errors / changes can be tested straight away without compiling the whole program",
            "Compiler, max 2: produces an executable file that runs without the translator / executable runs faster as it is already translated / source code is not given to customers so it cannot easily be copied or changed",
          ],
          model: `**While developing (interpreter)**
- An interpreter translates and runs the program **one statement at a time** and **stops at the line with the error**, so Leena can find and fix errors easily.
- She can **test a change straight away** without translating the whole program again.

**When distributing (compiler)**
- A compiler produces an **executable file**, so the co-operatives can run it **without needing the translator**, and it **runs faster**.
- The **source code is not distributed**, so customers cannot easily **copy or change** her code.`,
        },
        {
          id: "as-computer-science-5-5",
          part: "5.2",
          paper: "P1",
          cmd: "Describe",
          marks: 6,
          stem: "Leena is writing a high-level program for a fishing co-operative in Mahebourg. She will sell the finished program to other co-operatives.",
          q: "Describe three features of an Integrated Development Environment (IDE) that help Leena to find and correct errors in her program.",
          scheme: [
            "1 mark for each feature named, 1 mark for how it helps, max 3 features:",
            "Dynamic syntax checking: underlines/highlights syntax errors as code is typed, so they are fixed before running",
            "Breakpoints: stop the program at a chosen line so values can be inspected at that point",
            "Single stepping: runs the program one line at a time so the programmer can follow the path taken",
            "Variable/expression report window (watch window): shows the values of variables as the program runs, so the point where a value goes wrong can be found",
            "Context-sensitive prompts: suggest valid keywords/identifiers as code is typed, reducing typing errors",
            "Type checking / identifying undeclared variables",
          ],
          model: `1. **Dynamic syntax checking**: syntax errors are **highlighted as Leena types**, so she can fix them before the program is even run.
2. **Breakpoints**: she can **stop the program at a chosen line** and look at the state of the program at that point, to narrow down where a logic error happens.
3. **Variables/expressions report window** (used with **single stepping**): the program is run **one line at a time** while the window shows the **current values of variables**, so she can see the exact line where a value becomes wrong.`,
        },
      ],
      games: [
        {
          name: "OS Juggler",
          idea: "The player is the operating system of a busy phone. Apps, key presses and downloads arrive and must be given memory, CPU time and a driver.",
          how: "Requests fall into a queue. The player drags each into a memory block (without overlapping another app), gives it a CPU time slice, and routes device requests to the right driver. A crashed app happens when memory is overwritten. Interrupt cards jump the queue if their priority is higher.",
          teaches: "5.1 (memory, process, hardware management, interrupts)",
        },
        {
          name: "Translator Duel",
          idea: "The same buggy program is run through a compiler lane and an interpreter lane side by side, so students see when and how each one reports errors and runs.",
          how: "Students predict which lane stops first, at which line, and which produces a file to send to a customer. Then they pick IDE tools (breakpoint, watch window, single step) from a toolbelt to find a hidden logic error in as few moves as possible.",
          teaches: "5.2 (compiler vs interpreter, IDE debugging features)",
        },
      ],
    },
    "6": {
      gaps: "The notes name threats and protections but never explain how phishing differs from pharming, never work through finding an error with a parity block, and do not mention checksums being recalculated or a check digit being calculated from the other digits.",
      quick: `**Must-know definitions**
- **Phishing**: a legitimate-looking email or message that tricks the user into clicking a link or giving personal details.
- **Pharming**: malicious code installed on the computer or DNS server **redirects** the user to a fake website, even when they type the correct URL.
- **Checksum**: a value is calculated from a block of data and sent with it. The receiver **recalculates** it; if the two values differ, an error has occurred.
- **Check digit**: an extra digit **calculated from the other digits** (e.g. in an ISBN or barcode) and checked when the number is entered.
- **Parity block**: a parity bit for each byte and a parity byte for each column, so the row and column that are wrong locate the **exact bit** in error.

**Common mistakes**
- Saying validation makes data "correct". It only makes data **reasonable**. A valid date of birth can still be the wrong one.
- Saying a single parity bit finds all errors. If **two bits** change, the parity is still correct and the error is missed.
- Writing "firewall stops viruses". A firewall filters **network traffic**; anti-virus software detects and removes viruses.

**Exam technique**
- Threat questions: **name the threat + what it does + a specific counter-measure**.
- Parity block questions: count 1s across each row and down each column, then circle the crossing point.
- Name the exact validation check (range, format, length, presence, existence, type, check digit) and apply it to the field.`,
      questions: [
        {
          id: "as-computer-science-6-1",
          part: "6.1",
          paper: "P1",
          cmd: "Explain",
          marks: 3,
          stem: null,
          q: "Explain the difference between data security, data privacy and data integrity.",
          scheme: [
            "1 mark: data security: protecting data from loss, damage or unauthorised access",
            "1 mark: data privacy: keeping personal data confidential / only seen by those who have the right to see it / controlled by law",
            "1 mark: data integrity: data is accurate, complete and up to date / consistent",
          ],
          model: `- **Data security**: protecting data against **loss, damage or unauthorised access**.
- **Data privacy**: keeping **personal data confidential**, so it is only available to people with the right to see it.
- **Data integrity**: the data is **accurate, complete and consistent**.`,
        },
        {
          id: "as-computer-science-6-2",
          part: "6.1",
          paper: "P1",
          cmd: "Explain",
          marks: 4,
          stem: null,
          q: "Explain the difference between phishing and pharming, and give one way a user can reduce the risk of each.",
          scheme: [
            "1 mark: phishing: an email/message that appears to come from a legitimate source, asking the user to click a link or give personal details",
            "1 mark: pharming: malicious code on the computer/DNS server redirects the user to a fake website without their knowledge, even if the correct URL is typed",
            "1 mark: phishing prevention: do not click links in unexpected emails / check the sender's address / spam filter / type the website address yourself",
            "1 mark: pharming prevention: check the URL and that the site uses HTTPS with a valid certificate / anti-malware software / use a trusted DNS",
          ],
          model: `- **Phishing**: the user receives a **legitimate-looking email or message** that tries to get them to **click a link** or **reveal personal details**. The user has to take the action.
- **Pharming**: **malicious code** on the computer or a DNS server **redirects** the user to a **fake website**, even when they type the correct address. The user does nothing unusual.
- Reduce phishing: **do not click links** in unexpected emails; type the bank's address yourself and check the sender's address.
- Reduce pharming: check the site uses **HTTPS with a valid digital certificate** and run up-to-date **anti-malware** software.`,
        },
        {
          id: "as-computer-science-6-3",
          part: "6.2",
          paper: "P1",
          cmd: "Identify",
          marks: 3,
          stem: "An online form for a driving school in Quatre Bornes asks learners for their age in years, which must be a whole number from 17 to 99.",
          q: "(a) State the difference between validation and verification. [1]\n(b) Identify two validation checks that should be used on the age field, and describe each one for this field. [2]",
          scheme: [
            "(a) 1 mark: validation checks the data is reasonable/sensible/follows rules; verification checks the data has been entered or copied accurately / matches the original",
            "(b) 1 mark each, max 2: range check: age is from 17 to 99 inclusive / type check: age is an integer / presence check: the field is not left empty / length check: 2 characters",
          ],
          model: `**(a)** **Validation** checks that data is **reasonable** and follows set rules. **Verification** checks that data has been **entered or copied accurately**, matching the original.

**(b)**
- **Range check**: the age must be **between 17 and 99 inclusive**.
- **Type check**: the age must be a **whole number** (integer), so 18.5 or "eighteen" is rejected.`,
        },
        {
          id: "as-computer-science-6-4",
          part: "6.2",
          paper: "P1",
          cmd: "Identify",
          marks: 4,
          stem: `Four bytes and a parity byte are sent using even parity. The first bit of each byte is its parity bit. The parity byte gives even parity for each column. The block received is:

| | Bit 1 | Bit 2 | Bit 3 | Bit 4 | Bit 5 | Bit 6 | Bit 7 | Bit 8 |
|---|---|---|---|---|---|---|---|---|
| Byte 1 | 0 | 1 | 0 | 1 | 1 | 0 | 0 | 1 |
| Byte 2 | 0 | 1 | 1 | 0 | 0 | 1 | 1 | 0 |
| Byte 3 | 1 | 0 | 1 | 1 | 0 | 0 | 1 | 1 |
| Byte 4 | 1 | 1 | 0 | 0 | 0 | 1 | 0 | 1 |
| Parity byte | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 1 |`,
          q: "One bit has been changed during transmission. Identify the bit in error, explain how you found it, and write the corrected byte.",
          scheme: [
            "1 mark: byte 3 has an odd number of 1s (5), so the error is in byte 3",
            "1 mark: column/bit 5 has an odd number of 1s (1), so the error is in bit 5",
            "1 mark: the error is where they cross: byte 3, bit 5",
            "1 mark: corrected byte 3 is 10111011",
          ],
          model: `**Step 1, rows:** count the 1s in each byte. Bytes 1, 2 and 4 and the parity byte have an even number. **Byte 3** has **5** ones, which is odd, so the error is in byte 3.

**Step 2, columns:** count the 1s in each column, including the parity byte. Every column is even except **bit 5**, which has only **1** one.

**Step 3, cross:** the error is where the odd row and odd column meet: **byte 3, bit 5**. It was received as 0, so it should be 1.

Corrected byte 3: **10111011** (now 6 ones, even).`,
        },
        {
          id: "as-computer-science-6-5",
          part: "6.1",
          paper: "P1",
          cmd: "Explain",
          marks: 6,
          stem: "KazPharma, an online pharmacy in Mauritius, stores customer names, addresses and prescription records on its own server.",
          q: "Explain how KazPharma can protect this data from (a) loss and (b) unauthorised access.",
          scheme: [
            "(a) Loss, max 3: regular backups / stored off-site or in the cloud / disk mirroring or RAID so a second copy exists if one disk fails / uninterruptible power supply to prevent loss during a power cut / anti-malware to prevent ransomware destroying data",
            "(b) Unauthorised access, max 3: user accounts with strong passwords / biometrics or two-step verification / access rights so staff only see the records they need / firewall to filter incoming traffic / encryption so stolen data cannot be understood / anti-spyware / physical security of the server room",
            "Answers must explain how each measure protects, not only name it",
          ],
          model: `**(a) Protection from loss**
- Take **regular backups** of the database and keep a copy **off-site or in the cloud**, so the records can be restored after a fire or a server failure.
- Use **disk mirroring**, so data is written to two disks at once and a copy survives if one disk fails.
- Use an **uninterruptible power supply** so the server can shut down safely in a power cut without corrupting data.

**(b) Protection from unauthorised access**
- Give each member of staff a **user account** with a strong **password** or **biometric** login, and set **access rights** so, for example, a delivery driver can see addresses but not prescriptions.
- Use a **firewall** to filter incoming network traffic and block unauthorised connections to the server.
- **Encrypt** the stored records, so if the data is stolen it **cannot be understood** without the key.`,
        },
      ],
      games: [
        {
          name: "Inbox or Imposter",
          idea: "Students sort a stream of messages and website visits for a Mauritian bank customer into safe, phishing or pharming, then choose the counter-measure.",
          how: "Each card shows an email or a browser address bar. Students swipe it to Safe, Phishing or Pharming, then drag a defence (spam filter, check HTTPS certificate, anti-malware) onto it. Points only when both the threat and the defence are right.",
          teaches: "6.1 (threats and counter-measures)",
        },
        {
          name: "Parity Detective",
          idea: "A message grid arrives with one flipped bit hidden somewhere. Students must find and fix it before the next grid arrives.",
          how: "Students tap rows and columns to mark them odd or even. When they tap the crossing bit it flips back and the hidden word is revealed. Some rounds have two flipped bits and students must press 'Cannot locate' to learn the limit of parity.",
          teaches: "6.2 (parity bits, parity blocks, limits of parity)",
        },
      ],
    },
    "7": {
      gaps: "The notes name codes of conduct but not the eight principles of the ACM/IEEE Software Engineering Code, do not explain copyleft, and give no structure for a longer ethics answer.",
      quick: `**Must-know definitions**
- **Ethics**: moral principles that guide behaviour, beyond what the law requires.
- **ACM/IEEE Software Engineering Code of Ethics** has 8 principles: **Public, Client and employer, Product, Judgement, Management, Profession, Colleagues, Self**.
- **Copyright**: a legal right protecting the creator's original work from being copied, changed or distributed without permission.
- **Copyleft** (Free Software Foundation, e.g. the GPL): anyone may use, study, change and share the software, but changed versions must be released under the **same free terms**.
- **Open source**: the source code is available to view and modify; licence terms vary.

**Common mistakes**
- "Free software" in the FSF sense means **freedom**, not price. It can be sold.
- Saying shareware gives the source code. It does not; it is a **trial**, limited by time or features.
- One-word answers like "privacy". Explain **who** is affected and **how**.

**Exam technique**
- Ethics scenarios: name the **principle**, say what the right action is, and give a **consequence** of acting unethically (harm to the public, loss of trust, legal action).
- AI impact questions: aim for **social, economic and environmental** points, with a positive and a negative where the question allows.
- Licensing: match the licence to the need (paid support and closed code, or freedom to modify).`,
      questions: [
        {
          id: "as-computer-science-7-1",
          part: "7.1",
          paper: "P1",
          cmd: "Explain",
          marks: 2,
          stem: null,
          q: "Explain why professional bodies publish a code of conduct for computing professionals.",
          scheme: [
            "1 mark: sets out the standards of behaviour expected / guidance on acting ethically",
            "1 mark: protects the public / maintains trust in the profession / gives a basis for disciplinary action",
          ],
          model: `- It sets out the **standards of ethical behaviour** expected, so members know how to act when facing a difficult decision.
- It **protects the public** and maintains **trust** in the profession, and gives the body a basis to **discipline** members who break it.`,
        },
        {
          id: "as-computer-science-7-2",
          part: "7.1",
          paper: "P1",
          cmd: "Discuss",
          marks: 6,
          stem: "Anjali is a software engineer at a company in Ebene. She finds a bug in a payroll system that underpays some workers. Her manager tells her to say nothing so the system can launch on time.",
          q: "Discuss the ethical issues in this situation and what Anjali should do. Refer to principles from a professional code of conduct.",
          scheme: [
            "Up to 6 marks from:",
            "Public principle: the workers would be harmed (underpaid), so the public interest must come first",
            "Product principle: software should meet the highest professional standards / known defects should not be released",
            "Client and employer principle: act in the best interest of the employer and client, but consistent with the public interest / launching a faulty system damages the employer's reputation and could lead to legal action",
            "Judgement principle: maintain integrity and independence in professional judgement, not just follow orders",
            "Management principle: managers should promote an ethical approach; the manager is not doing so",
            "Action: Anjali should document the bug and report it, escalate to more senior management if her manager refuses, and not sign off the system",
            "Consequence: workers underpaid / loss of trust / company could face legal action / Anjali could be disciplined by the professional body",
          ],
          model: `**Public principle**: software engineers must act in the **public interest**. Workers would be **underpaid**, which causes real financial harm, so staying quiet would break this principle.

**Product principle**: products should meet the **highest professional standards**. Releasing software with a **known defect** goes against this.

**Client and employer / Judgement principles**: Anjali should act in her **employer's best interest**, but not at the cost of the public. Launching a faulty payroll could lead to **complaints, legal action and damage to the company's reputation**, so reporting the bug actually protects the employer too. She must keep **integrity in her own judgement**, rather than simply follow an instruction she knows is wrong.

**Management principle**: her manager should be promoting ethical practice, and is not.

**What she should do**: **document** the bug and its effect, **report** it formally, and **escalate** to more senior management if her manager refuses. She should not sign off the system as working.

**Overall**: keeping quiet might save time, but the harm to workers and the risk to the company make reporting the only ethical choice.`,
        },
        {
          id: "as-computer-science-7-3",
          part: "7.1",
          paper: "P1",
          cmd: "Explain",
          marks: 2,
          stem: null,
          q: "Explain why copyright legislation is needed for software.",
          scheme: [
            "1 mark: software is easy to copy and distribute digitally at almost no cost",
            "1 mark: copyright protects the creator's work so they can control its use and earn money from it / rewards the investment in developing it / encourages innovation",
          ],
          model: `- Software can be **copied and distributed** very easily and at almost no cost.
- Copyright gives the creator **legal control** over copying and selling their work, so they can **earn a return** on the time and money spent developing it.`,
        },
        {
          id: "as-computer-science-7-4",
          part: "7.1",
          paper: "P1",
          cmd: "Compare",
          marks: 4,
          stem: "A Mauritian start-up is choosing a licence for its new booking app.",
          q: "Compare Free Software Foundation licensing with shareware licensing.",
          scheme: [
            "FSF, max 2: source code is provided / users are free to run, study, modify and redistribute the software / modified versions must be released under the same free licence (copyleft) / it may be sold, 'free' refers to freedom not price",
            "Shareware, max 2: users can try it free for a limited time or with limited features / they must pay to keep using it or for the full version / source code is not provided / users cannot modify or redistribute it",
            "Must be a comparison: max 3 if two separate descriptions with no comparison",
          ],
          model: `- **Source code**: an FSF licence **provides the source code**, but shareware **does not**.
- **Changes**: under FSF, users can **study, modify and share** the program, but any changed version must be released under the **same free terms** (copyleft). Shareware users **cannot modify or redistribute** it.
- **Payment**: FSF software can be given away or sold, because "free" means **freedom**. Shareware is a **free trial**, limited by **time or features**, and users must **pay** to keep using the full version.`,
        },
        {
          id: "as-computer-science-7-5",
          part: "7.1",
          paper: "P1",
          cmd: "Discuss",
          marks: 6,
          stem: "A bank in Port Louis plans to replace most of its customer service staff with an AI chatbot that answers questions and approves small loans.",
          q: "Discuss the social, economic and environmental impacts of the bank using Artificial Intelligence (AI) in this way.",
          scheme: [
            "Up to 6 marks, max 4 from any one area:",
            "Social: available 24/7 / faster answers / some customers (e.g. older people) may prefer human contact or struggle to use it / bias in training data could lead to unfair loan decisions / unclear accountability for a wrong decision / privacy of customer data used by the AI",
            "Economic: lower staffing costs for the bank / loss of customer service jobs / new jobs created in developing and maintaining AI / staff need retraining",
            "Environmental: training and running AI uses large amounts of electricity in data centres / fewer staff travelling to branches / hardware has an environmental cost",
            "A balanced answer with a conclusion is needed for full marks",
          ],
          model: `**Social**
- Customers can get help **24 hours a day** without queueing.
- Some customers, such as older people, may find a chatbot hard to use and prefer a **human**.
- If the AI was trained on **biased data**, it could **unfairly refuse loans** to some groups, and it is unclear **who is accountable** for a wrong decision.

**Economic**
- The bank **saves on staff costs**, but many customer service workers could **lose their jobs**.
- New jobs are created in **developing and monitoring** the AI, though staff would need **retraining**.

**Environmental**
- Training and running AI models in data centres uses **a lot of electricity**, adding to carbon emissions.
- Fewer customers may need to travel to a branch, reducing some travel.

**Conclusion**: the chatbot brings speed and savings, but the bank should keep human staff for complex cases and loan decisions, and check the AI for bias.`,
        },
      ],
      games: [
        {
          name: "Code of Conduct Court",
          idea: "Students act as a professional body's panel judging short cases of software engineers' choices, citing the ACM/IEEE principle broken or followed.",
          how: "A case card is read out (e.g. hiding a bug, copying a colleague's code, overcharging a client). Teams play principle cards (Public, Product, Colleagues...) and argue a verdict and a sanction in 60 seconds. The class votes; points go to teams whose principle matches the model ruling.",
          teaches: "7.1 (ethics, codes of conduct, consequences)",
        },
        {
          name: "Licence Shop",
          idea: "Customers with different needs walk into a software shop and students must hand them the right licence.",
          how: "Each customer has a need (wants to change the code, wants paid support, wants to try before buying, wants to build a closed product). Students pick from FSF, open source, shareware or commercial licence boxes. A wrong pick shows the problem that would follow, such as being forced to release changes under copyleft.",
          teaches: "7.1 (copyright, software licensing)",
        },
      ],
    },
    "8": {
      gaps: "The notes list key terms without exam definitions, never explain what referential integrity actually prevents, skip what a data dictionary contains and the SQL data types, and give no full worked normalisation or FOREIGN KEY syntax.",
      quick: `**Must-know definitions**
- **Candidate key**: any attribute (or set of attributes) that could uniquely identify every record; the one chosen is the **primary key**.
- **Foreign key**: an attribute in one table that is the **primary key of another table**, used to create a relationship.
- **Referential integrity**: every foreign key value must match an existing primary key value, so you cannot add a lesson for a student who does not exist, or delete a student who still has lessons.
- **Data dictionary**: stores **metadata**: table names, field names, data types, field sizes, validation rules, keys and relationships.
- **Partial dependency**: a non-key attribute depends on only **part** of a composite key (removed for 2NF). **Non-key dependency**: a non-key attribute depends on another non-key attribute (removed for 3NF).

**Common mistakes**
- Leaving a many-to-many relationship in the final design. Add a **link table** whose key is made of both foreign keys.
- Text values in SQL without quotes: WHERE TeacherID = 'T03', not = T03.
- Forgetting the ON condition in an INNER JOIN, which joins every row with every row.

**Exam technique**
- SQL data types used in 9618: CHARACTER, VARCHAR(n), BOOLEAN, INTEGER, REAL, DATE, TIME.
- Add a foreign key with FOREIGN KEY (Field) REFERENCES Table(Field).
- Normalisation answers: write each table as TABLE(**Key**, Field, Field) and say which dependency each step removes.`,
      questions: [
        {
          id: "as-computer-science-8-1",
          part: "8.1",
          paper: "P1",
          cmd: "Explain",
          marks: 4,
          stem: null,
          q: "Explain two limitations of using a flat file to store data, compared with a relational database.",
          scheme: [
            "1 mark for each limitation, 1 mark for the explanation, max 2 limitations:",
            "Data redundancy: the same data is stored many times, wasting storage space",
            "Data inconsistency: if repeated data is updated in one place but not another, copies disagree",
            "Data dependency / program-data dependence: programs are written for the file structure, so changing the structure means changing every program",
            "Difficult to search / query flexibly or to control access to parts of the data",
          ],
          model: `1. **Data redundancy**: the same data, such as a customer's address, is **repeated in many records**, which wastes storage space.
2. **Data inconsistency**: if that address changes and is updated in **some records but not others**, the copies **no longer agree**, so the data cannot be trusted.`,
        },
        {
          id: "as-computer-science-8-2",
          part: "8.1",
          paper: "P1",
          cmd: "Identify",
          marks: 3,
          stem: `A music school in Quatre Bornes uses a relational database with three tables:

STUDENT(StudentID, SName, Phone)
TEACHER(TeacherID, TName, Instrument)
LESSON(LessonID, StudentID, TeacherID, LessonDate)`,
          q: "(a) Identify the foreign keys in the LESSON table. [1]\n(b) State the relationship between STUDENT and LESSON and explain your answer. [2]",
          scheme: [
            "(a) 1 mark: StudentID and TeacherID (both needed)",
            "(b) 1 mark: one-to-many (1:M), from STUDENT to LESSON",
            "(b) 1 mark: one student can have many lessons, but each lesson is for only one student",
          ],
          model: `**(a)** **StudentID** and **TeacherID**: each is the primary key of another table.

**(b)** **One-to-many** (one STUDENT to many LESSON). One student can have **many lessons**, but each lesson record holds **only one** StudentID.`,
        },
        {
          id: "as-computer-science-8-3",
          part: "8.3",
          paper: "P1",
          cmd: "Write",
          marks: 4,
          stem: `A music school in Quatre Bornes uses a relational database with three tables:

STUDENT(StudentID, SName, Phone)
TEACHER(TeacherID, TName, Instrument)
LESSON(LessonID, StudentID, TeacherID, LessonDate)`,
          q: "TeacherID is always 3 characters, for example T03. TName is up to 30 characters and Instrument is up to 20 characters. Write the SQL script to create the TEACHER table.",
          scheme: [
            "1 mark: CREATE TABLE TEACHER( ... );",
            "1 mark: TeacherID CHARACTER(3) or VARCHAR(3)",
            "1 mark: TName VARCHAR(30) and Instrument VARCHAR(20)",
            "1 mark: PRIMARY KEY (TeacherID) or PRIMARY KEY after the TeacherID definition",
          ],
          model: `Plan: one line per field with a suitable data type and size, then say which field is the primary key.

    CREATE TABLE TEACHER(
        TeacherID CHARACTER(3),
        TName VARCHAR(30),
        Instrument VARCHAR(20),
        PRIMARY KEY (TeacherID)
    );

CHARACTER(3) fits because the ID always has exactly 3 characters; VARCHAR suits names whose length varies.`,
        },
        {
          id: "as-computer-science-8-4",
          part: "8.3",
          paper: "P1",
          cmd: "Write",
          marks: 4,
          stem: `A music school in Quatre Bornes uses a relational database with three tables:

STUDENT(StudentID, SName, Phone)
TEACHER(TeacherID, TName, Instrument)
LESSON(LessonID, StudentID, TeacherID, LessonDate)`,
          q: "Write an SQL query to display the name of each student and the date of each of their lessons with the teacher whose ID is T03. The results must be in date order, earliest first.",
          scheme: [
            "1 mark: SELECT STUDENT.SName, LESSON.LessonDate",
            "1 mark: FROM STUDENT INNER JOIN LESSON ON STUDENT.StudentID = LESSON.StudentID (or a WHERE join)",
            "1 mark: WHERE LESSON.TeacherID = 'T03'",
            "1 mark: ORDER BY LESSON.LessonDate (ASC optional)",
          ],
          model: `Plan: the name is in STUDENT and the date is in LESSON, so I need a **join** on the shared key StudentID, then a condition on TeacherID and a sort.

    SELECT STUDENT.SName, LESSON.LessonDate
    FROM STUDENT
    INNER JOIN LESSON ON STUDENT.StudentID = LESSON.StudentID
    WHERE LESSON.TeacherID = 'T03'
    ORDER BY LESSON.LessonDate;

ORDER BY sorts ascending (earliest first) by default.`,
        },
        {
          id: "as-computer-science-8-5",
          part: "8.1",
          paper: "P1",
          cmd: "Normalise",
          marks: 6,
          stem: `A hardware shop in Rose-Belle stores orders in one unnormalised table:

ORDER(OrderID, OrderDate, CustomerID, CustomerName, ItemCode, ItemDescription, Quantity)

One order can contain many items, so ItemCode, ItemDescription and Quantity repeat for each order. Each item can appear on many orders.`,
          q: "Normalise this data to Third Normal Form (3NF). Show the tables at each stage and give the primary key of each table.",
          scheme: [
            "1 mark: 1NF: repeating group removed, e.g. ORDER(OrderID, OrderDate, CustomerID, CustomerName) and ORDER_ITEM(OrderID, ItemCode, ItemDescription, Quantity)",
            "1 mark: composite primary key OrderID + ItemCode identified for ORDER_ITEM",
            "1 mark: 2NF: partial dependency removed: ItemDescription depends only on ItemCode, so ITEM(ItemCode, ItemDescription)",
            "1 mark: ORDER_ITEM(OrderID, ItemCode, Quantity) with Quantity depending on the whole key",
            "1 mark: 3NF: non-key dependency removed: CustomerName depends on CustomerID, so CUSTOMER(CustomerID, CustomerName)",
            "1 mark: ORDER(OrderID, OrderDate, CustomerID) with CustomerID as a foreign key",
          ],
          model: `Primary keys are shown in **bold**.

**1NF: remove the repeating group** (the item details):
- ORDER(**OrderID**, OrderDate, CustomerID, CustomerName)
- ORDER_ITEM(**OrderID, ItemCode**, ItemDescription, Quantity): composite key, because one order has many items and one item is on many orders.

**2NF: remove partial dependencies.** ItemDescription depends only on **ItemCode**, not the whole key. Quantity depends on both (how many of this item on this order).
- ITEM(**ItemCode**, ItemDescription)
- ORDER_ITEM(**OrderID, ItemCode**, Quantity)
- ORDER(**OrderID**, OrderDate, CustomerID, CustomerName)

**3NF: remove non-key dependencies.** CustomerName depends on **CustomerID**, which is not the key of ORDER.
- CUSTOMER(**CustomerID**, CustomerName)
- ORDER(**OrderID**, OrderDate, CustomerID), where CustomerID is a foreign key
- ORDER_ITEM(**OrderID, ItemCode**, Quantity)
- ITEM(**ItemCode**, ItemDescription)`,
        },
      ],
      games: [
        {
          name: "Key Keeper",
          idea: "Students guard a database. Records try to enter tables, and some break referential integrity or duplicate a primary key.",
          how: "A record card slides towards a table. Students let it in or block it, and must name the rule when blocking (duplicate primary key, foreign key with no match, deleting a parent with children). A score multiplier grows with each correct reason.",
          teaches: "8.1 (keys, relationships, referential integrity)",
        },
        {
          name: "Split the Table",
          idea: "A messy unnormalised table of a Mauritian shop's orders must be cut into 3NF tables using scissors and glue tools.",
          how: "Students drag columns into new tables, pick primary keys and draw relationship lines. At each stage the game flags remaining repeating groups, partial dependencies or non-key dependencies in red. A final SQL challenge asks them to write the JOIN that rebuilds the original view.",
          teaches: "8.1 (normalisation, E-R), 8.3 (SQL JOIN)",
        },
      ],
    },
    "9": {
      gaps: "The notes give no exam definition of stepwise refinement, no identifier table, no method for writing an algorithm from a problem statement, and no practice at finding errors in given pseudocode.",
      quick: `**Must-know definitions**
- **Abstraction**: removing unnecessary details so that only the information needed to solve the problem is kept.
- **Decomposition**: breaking a complex problem into smaller sub-problems that are easier to solve.
- **Stepwise refinement**: breaking each step of an algorithm down into more detailed steps, repeatedly, until each step can be written as program code.
- **Identifier table**: lists each identifier with its data type and what it is used for. Write one before coding.

**Common mistakes**
- Starting a running maximum at 0 when values could be negative. Start it at the **first value** or a value below the lowest possible.
- Validation loops that ask once and never repeat: use REPEAT ... UNTIL valid, or a WHILE that re-inputs.
- Outputting inside the loop when the question wants one result at the end.
- Using = for assignment. In Cambridge pseudocode assignment is ←, and = is a comparison.

**Exam technique**
- Before writing: list **inputs, processes, outputs**. Then list the small jobs: input and validate, loop, decisions, totals, output.
- Use meaningful identifiers and indent every block.
- Check with a quick trace using one **normal**, one **boundary** and one **invalid** value.
- In "find the errors" questions, give the **line number, the error and the correction**.`,
      questions: [
        {
          id: "as-computer-science-9-1",
          part: "9.1",
          paper: "P2",
          cmd: "Explain",
          marks: 2,
          stem: "A programmer is writing a bus timetable app for travellers in Mauritius.",
          q: "Explain what is meant by abstraction, using an example from the bus timetable app.",
          scheme: [
            "1 mark: abstraction is removing unnecessary details / keeping only the details needed to solve the problem",
            "1 mark: suitable example, e.g. keep stop names, routes and departure times but ignore the bus colour, driver's name or exact road layout",
          ],
          model: `- **Abstraction** means **removing unnecessary details** so only the information needed to solve the problem is kept.
- Example: the app keeps the **stop names, route numbers and departure times**, but leaves out details such as the **colour of the bus** or the **driver's name**.`,
        },
        {
          id: "as-computer-science-9-2",
          part: "9.1",
          paper: "P2",
          cmd: "Describe",
          marks: 4,
          stem: "A website needs a module to 'Check that a new password is strong'. A strong password has at least 8 characters, at least one digit and at least one upper case letter.",
          q: "Explain what is meant by stepwise refinement, and use it to refine the step 'Check that a new password is strong' into more detailed steps.",
          scheme: [
            "1 mark: stepwise refinement is breaking a step down into smaller, more detailed steps repeatedly until each can be coded",
            "Up to 3 marks for refined steps:",
            "Input the password / find its length and check it is 8 or more",
            "Loop through each character of the password",
            "Count (or flag) digits and upper case letters",
            "After the loop: strong only if length >= 8 AND at least one digit AND at least one upper case letter, otherwise not strong",
          ],
          model: `**Stepwise refinement** is breaking a step down into **smaller, more detailed steps**, then breaking those down again, until each step is simple enough to **write as code**.

Refining the step:
1. Input the password.
2. Check the length:
   2.1 Find LENGTH(Password).
   2.2 Record whether it is 8 or more.
3. Check each character:
   3.1 Set DigitCount and UpperCount to 0.
   3.2 For each character from position 1 to the length:
       3.2.1 If it is between "0" and "9", add 1 to DigitCount.
       3.2.2 If it is between "A" and "Z", add 1 to UpperCount.
4. Decide: if the length is 8 or more AND DigitCount > 0 AND UpperCount > 0, the password is strong; otherwise it is not.`,
        },
        {
          id: "as-computer-science-9-3",
          part: "9.2",
          paper: "P2",
          cmd: "Identify",
          marks: 3,
          stem: `This pseudocode should input 20 test marks and output, once, how many marks are greater than 50.

    01  Count ← 1
    02  FOR Index ← 1 TO 20
    03      INPUT Mark
    04      IF Mark < 50 THEN
    05          Count ← Count + 1
    06      ENDIF
    07      OUTPUT Count
    08  NEXT Index`,
          q: "Identify the three errors in the pseudocode. For each error, give the line number and the correction.",
          scheme: [
            "1 mark: line 01: Count should be initialised to 0 (Count ← 0)",
            "1 mark: line 04: condition should be Mark > 50",
            "1 mark: line 07: OUTPUT Count should be moved after NEXT Index (outside the loop)",
          ],
          model: `How I checked: I traced it with two marks in my head (60 and 40). Count started at 1, 40 was counted instead of 60, and a number was printed every time round.

| Line | Error | Correction |
|---|---|---|
| 01 | Count starts at 1, so the result is 1 too high | Count ← 0 |
| 04 | Counts marks **below** 50 | IF Mark > 50 THEN |
| 07 | Output is inside the loop, so it prints 20 times | Move OUTPUT Count to after NEXT Index |`,
        },
        {
          id: "as-computer-science-9-4",
          part: "9.2",
          paper: "P2",
          cmd: "Write an algorithm",
          marks: 8,
          stem: "Surya drives a minibus between Centre de Flacq and Port Louis. He wants a program to record the number of passengers he carried on each of the 7 days of a week. Each daily number must be a whole number from 0 to 30.",
          q: "Write pseudocode for an algorithm that:\n- inputs the number of passengers for each of the 7 days\n- validates each input and asks again until it is valid\n- calculates and outputs the total and the average number of passengers per day\n- outputs the day number (1 to 7) that had the most passengers. If two days are equal, output the first one.",
          scheme: [
            "1 mark: loop that runs exactly 7 times",
            "1 mark: input inside the loop with a prompt",
            "1 mark: validation loop that repeats while the value is < 0 or > 30",
            "1 mark: running total initialised to 0 and updated with each valid value",
            "1 mark: highest initialised suitably (e.g. -1 or first value) and compared with each value",
            "1 mark: day number of the highest stored when a new highest is found, using > so the first equal day is kept",
            "1 mark: average calculated as Total / 7 after the loop",
            "1 mark: total, average and busiest day output after the loop",
          ],
          model: `**Step 1, understand.** Inputs: 7 numbers. Rule: each from 0 to 30. Outputs: total, average, busiest day. Test by hand: 12, 30, 0, 18, 30, 5, 10 gives total 105, average 15, busiest day 2 (the first 30).

**Step 2, decompose.**
1. Loop 7 times (FOR, because the count is known).
2. Input and validate (REPEAT, because it must run at least once).
3. Add to the total.
4. Compare with the highest so far; if bigger, remember the value and the day. Use > not >=, so a later equal day does not replace the first.
5. After the loop: work out the average and output everything.

**Step 3, pseudocode.**

    DECLARE Day : INTEGER
    DECLARE Passengers : INTEGER
    DECLARE Total : INTEGER
    DECLARE Highest : INTEGER
    DECLARE BusiestDay : INTEGER
    DECLARE Average : REAL

    Total ← 0
    Highest ← -1          // lower than any valid value
    BusiestDay ← 0

    FOR Day ← 1 TO 7
        REPEAT
            OUTPUT "Enter passengers for day ", Day
            INPUT Passengers
            IF Passengers < 0 OR Passengers > 30 THEN
                OUTPUT "Invalid: enter a number from 0 to 30"
            ENDIF
        UNTIL Passengers >= 0 AND Passengers <= 30
        Total ← Total + Passengers
        IF Passengers > Highest THEN
            Highest ← Passengers
            BusiestDay ← Day
        ENDIF
    NEXT Day

    Average ← Total / 7
    OUTPUT "Total passengers: ", Total
    OUTPUT "Average per day: ", Average
    OUTPUT "Busiest day: ", BusiestDay

**Step 4, check.** On day 2, an input of 31 is rejected and 30 is accepted (boundary). On day 5 the value 30 is not greater than 30, so BusiestDay stays 2. Total 105, average 15.0. Matches the hand test.`,
        },
        {
          id: "as-computer-science-9-5",
          part: "9.2",
          paper: "P2",
          cmd: "Describe",
          marks: 3,
          stem: null,
          q: "An algorithm can be written as structured English, a flowchart or pseudocode. Describe one advantage of each method.",
          scheme: [
            "1 mark: structured English: uses plain English keywords so it is easy for non-programmers/clients to understand",
            "1 mark: flowchart: visual/graphical, so the flow of control (decisions and loops) is easy to follow",
            "1 mark: pseudocode: close to program code, so it is easy to convert into a high-level language / not tied to one language",
          ],
          model: `- **Structured English**: uses a limited set of **plain English** words, so a **client who is not a programmer** can check the steps.
- **Flowchart**: **graphical**, so the **flow of control**, such as decisions and loops, is easy to see at a glance.
- **Pseudocode**: **close to real program code**, so it is quick to **translate** into any high-level language, without worrying about one language's exact syntax.`,
        },
      ],
      games: [
        {
          name: "Bug Hunt Bus Route",
          idea: "A minibus follows a pseudocode route card line by line. Hidden bugs make it stop at the wrong place or loop forever.",
          how: "Students watch the bus trace the code with live variable boxes. When the output is wrong, they tap the faulty line, choose the fix from three options, and replay. Fewer replays earn more stars. Levels add off-by-one loops, wrong comparison operators and outputs inside loops.",
          teaches: "9.2 (tracing, finding and correcting errors)",
        },
        {
          name: "Refine It Down",
          idea: "A big vague task card (e.g. 'Run the school canteen till') must be split into smaller and smaller cards until each one is a single pseudocode statement.",
          how: "Students drag a card into the splitter and type 2 to 4 sub-steps. The game only accepts a card as finished when it matches a code pattern (INPUT, assignment, IF, loop). A timer rewards complete trees. Teachers can compare trees from different groups to discuss abstraction and decomposition.",
          teaches: "9.1 (abstraction, decomposition, stepwise refinement)",
        },
      ],
    },
    "10": {
      gaps: "The notes never use an array of records, never write a linear search as a function that returns an index, do not show how a stack pointer moves or that popped data stays in the array, and miss the improved bubble sort with a NoSwaps flag.",
      quick: `**Must-know definitions**
- **Record**: a user-defined data type that groups several fields of **different data types** under one identifier.
- **Array**: a fixed number of elements of the **same data type**, accessed by an **index**. A 2D array is accessed as Grid[Row, Column].
- **Stack**: LIFO; one **top pointer**. **Queue**: FIFO; **front** and **rear** pointers. **Linked list**: each node holds data and a **pointer** to the next node; a **start pointer** marks the first node and a **null pointer** marks the end.

**Common mistakes**
- Choosing INTEGER for a phone number. Use STRING: it is not used in arithmetic and may start with 0 or +.
- Thinking POP deletes the data. Only the **pointer** moves; the old value stays in the array until it is overwritten.
- Opening a file FOR WRITE when the data should be added to the end. WRITE **overwrites**; use APPEND.
- Reading past the end of a file: loop WHILE NOT EOF(FileName).

**Exam technique**
- Array of records: DECLARE Repairs : ARRAY[1:100] OF RepairRecord, then Repairs[Index].Phone.
- Linear search: use a WHILE loop with a Found flag or index so it **stops early** when the item is found, and return a value such as -1 if it is not found.
- Improved bubble sort: a NoSwaps flag ends the sort early when a whole pass makes no swaps.
- Always check **full** before push/enqueue and **empty** before pop/dequeue.`,
      questions: [
        {
          id: "as-computer-science-10-1",
          part: "10.1",
          paper: "P2",
          cmd: "State",
          marks: 4,
          stem: "A phone repair shop in Curepipe stores, for each repair: the customer's phone number (for example 57123456), the repair cost in rupees (for example 1250.50), whether the repair is finished, and the date the phone was booked in.",
          q: "State the most appropriate data type for each of the four items. Justify your choice for the phone number.",
          scheme: [
            "1 mark: phone number: STRING, because it is not used in calculations / may begin with 0 or + / may contain spaces",
            "1 mark: repair cost: REAL",
            "1 mark: finished: BOOLEAN",
            "1 mark: date booked in: DATE",
          ],
          model: `| Item | Data type |
|---|---|
| Phone number | **STRING**: it is never used in arithmetic, and a number could start with 0 or + which an INTEGER would lose |
| Repair cost | **REAL**: it can have a decimal part (cents) |
| Finished | **BOOLEAN**: only TRUE or FALSE |
| Date booked in | **DATE** |`,
        },
        {
          id: "as-computer-science-10-2",
          part: "10.1, 10.2",
          paper: "P2",
          cmd: "Write",
          marks: 3,
          stem: "A phone repair shop in Curepipe stores, for each repair: the customer's phone number (for example 57123456), the repair cost in rupees (for example 1250.50), whether the repair is finished, and the date the phone was booked in.",
          q: "Write pseudocode to declare a record type RepairRecord with the fields Phone, Cost, Repaired and DateIn, and a global array Repairs that can hold 100 of these records.",
          scheme: [
            "1 mark: TYPE RepairRecord ... ENDTYPE",
            "1 mark: four fields declared with suitable data types",
            "1 mark: DECLARE Repairs : ARRAY[1:100] OF RepairRecord",
          ],
          model: `    TYPE RepairRecord
        DECLARE Phone : STRING
        DECLARE Cost : REAL
        DECLARE Repaired : BOOLEAN
        DECLARE DateIn : DATE
    ENDTYPE

    DECLARE Repairs : ARRAY[1:100] OF RepairRecord

Each field is then reached with a dot, e.g. Repairs[3].Cost.`,
        },
        {
          id: "as-computer-science-10-3",
          part: "10.2",
          paper: "P2",
          cmd: "Write",
          marks: 6,
          stem: "The global array Repairs[1:100] of RepairRecord holds the shop's 100 repairs. Each record has the fields Phone (STRING), Cost (REAL), Repaired (BOOLEAN) and DateIn (DATE).",
          q: "Write pseudocode for a function FindRepair() that takes a phone number as a parameter and performs a linear search of Repairs. It returns the index of the first record with that phone number, or -1 if there is none. The search must stop as soon as the phone number is found.",
          scheme: [
            "1 mark: function header with STRING parameter and RETURNS INTEGER",
            "1 mark: result/flag initialised to -1 and index initialised to 1",
            "1 mark: conditional loop that stops at the end of the array (index <= 100)",
            "1 mark: loop also stops when found",
            "1 mark: compares Repairs[Index].Phone with the parameter and stores the index when equal",
            "1 mark: index incremented inside the loop and result returned after the loop, ENDFUNCTION",
          ],
          model: `**Understand:** input is one phone number; output is an index or -1. "Stop as soon as found" means a **conditional** loop, not a FOR loop.

**Decompose:** start at index 1 with result -1; loop while there are records left AND nothing found; compare; move on; return.

    FUNCTION FindRepair(SearchPhone : STRING) RETURNS INTEGER
        DECLARE Index : INTEGER
        DECLARE Result : INTEGER
        Result ← -1
        Index ← 1
        WHILE Index <= 100 AND Result = -1
            IF Repairs[Index].Phone = SearchPhone THEN
                Result ← Index        // found: this also ends the loop
            ENDIF
            Index ← Index + 1
        ENDWHILE
        RETURN Result
    ENDFUNCTION

**Check:** if the number is in record 3, the loop runs for indexes 1, 2, 3, then Result is 3 and the loop stops. If it is not in the array, Index reaches 101, the loop ends and -1 is returned.`,
        },
        {
          id: "as-computer-science-10-4",
          part: "10.3",
          paper: "P2",
          cmd: "Write",
          marks: 5,
          stem: "The global array Repairs[1:100] of RepairRecord holds the shop's 100 repairs. Each record has the fields Phone (STRING), Cost (REAL), Repaired (BOOLEAN) and DateIn (DATE).",
          q: "Write pseudocode for a procedure SaveUnrepaired() that writes the phone number of every repair that is not finished to a new text file ToDo.txt, one per line. After closing the file, it outputs how many phone numbers were written.",
          scheme: [
            "1 mark: file opened FOR WRITE (and closed after the loop)",
            "1 mark: loop through all 100 records",
            "1 mark: checks Repaired = FALSE (or NOT Repaired)",
            "1 mark: WRITEFILE of the Phone field",
            "1 mark: counter initialised, incremented when a line is written, and output after CLOSEFILE",
          ],
          model: `**Plan:** a new file, so mode **WRITE**. Every record must be checked, so a **FOR** loop is right. Count as I write.

    PROCEDURE SaveUnrepaired()
        DECLARE Index : INTEGER
        DECLARE Count : INTEGER
        Count ← 0
        OPENFILE "ToDo.txt" FOR WRITE
        FOR Index ← 1 TO 100
            IF Repairs[Index].Repaired = FALSE THEN
                WRITEFILE "ToDo.txt", Repairs[Index].Phone
                Count ← Count + 1
            ENDIF
        NEXT Index
        CLOSEFILE "ToDo.txt"
        OUTPUT Count, " phones still to be repaired"
    ENDPROCEDURE`,
        },
        {
          id: "as-computer-science-10-5",
          part: "10.4",
          paper: "P2",
          cmd: "Complete",
          marks: 5,
          stem: "A stack is implemented using a 1D array Stack[1:5] and a variable TopPointer. TopPointer is 0 when the stack is empty and points to the top item otherwise. The array starts empty.",
          q: "(a) The following operations are carried out in order: PUSH 'A', PUSH 'B', POP, PUSH 'C', PUSH 'D', POP. Give the value returned by each POP, the final value of TopPointer, and the contents of Stack[1] to Stack[3] after the operations. [4]\n(b) State how the removal of items from a queue differs from a stack. [1]",
          scheme: [
            "(a) 1 mark: first POP returns 'B'",
            "(a) 1 mark: second POP returns 'D'",
            "(a) 1 mark: final TopPointer = 2",
            "(a) 1 mark: Stack[1] = 'A', Stack[2] = 'C', Stack[3] = 'D' (still in the array but not part of the stack)",
            "(b) 1 mark: a queue removes the item that was added first (FIFO) from the front; a stack removes the item added last (LIFO) from the top",
          ],
          model: `**(a)** Track the pointer after each step:

| Operation | TopPointer | Stack[1] | Stack[2] | Stack[3] | Returned |
|---|---|---|---|---|---|
| PUSH 'A' | 1 | A | | | |
| PUSH 'B' | 2 | A | B | | |
| POP | 1 | A | B | | **B** |
| PUSH 'C' | 2 | A | C | | |
| PUSH 'D' | 3 | A | C | D | |
| POP | 2 | A | C | D | **D** |

- The POPs return **'B'** then **'D'**.
- Final **TopPointer = 2**.
- Stack[1] = 'A', Stack[2] = 'C', Stack[3] = **'D'**. 'D' is still in the array because POP only moves the pointer, but it is **no longer part of the stack**.

**(b)** A queue removes the item that has been there **longest**, from the **front** (FIFO), while a stack removes the item added **most recently**, from the **top** (LIFO).`,
        },
      ],
      games: [
        {
          name: "Plate Tower and Taxi Rank",
          idea: "Two side-by-side areas: a tower of plates (stack) and a Port Louis taxi rank (queue). The same arrivals and departures are applied to both, and students predict who leaves each one.",
          how: "Event cards (arrive X, leave one) are dealt. Students move the top or front pointer and pick the item that leaves before the animation plays. Pointers are drawn on an array strip under each area, so students see that leaving items stay in the array but outside the pointers. Full and empty errors must be caught.",
          teaches: "10.4 (stack, queue, pointers, array implementation)",
        },
        {
          name: "Record Builder Workshop",
          idea: "Students design record types for real Mauritian businesses (bus pass, repair job, library loan) by picking a data type for every field.",
          how: "Field cards arrive with sample values (57123456, 1250.50, TRUE, 12/03/2027). Students drop each into a data type bin and type a one-line reason. Then a search robot runs their record array: if a phone number was stored as INTEGER, a leading-zero number breaks the search and they must fix it.",
          teaches: "10.1 (data types, records), 10.2 (arrays of records, linear search)",
        },
      ],
    },
    "11": {
      gaps: "The notes miss MOD, DIV, string concatenation with &, STR_TO_NUM in real use, a worked example of what BYVAL vs BYREF actually output, and any full program that reads and splits lines from a file.",
      quick: `**Must-know definitions**
- **Parameter passed by value (BYVAL)**: a copy of the value is passed; changes inside the subroutine do not affect the original variable.
- **Parameter passed by reference (BYREF)**: the address of the variable is passed; changes inside the subroutine change the original.
- **Function**: a subroutine that **returns a single value** and is used in an expression. **Procedure**: called as a statement with CALL; may return values through BYREF parameters.
- **Local variable**: declared inside a subroutine and only accessible there. **Global variable**: accessible from anywhere in the program.

**Common mistakes**
- Forgetting that MID(S, x, y) starts at position **x** and takes **y** characters, and that positions start at 1.
- Comparing a number read from a file as text. Use STR_TO_NUM before doing arithmetic.
- Calling a procedure inside an expression, or using CALL with a function.
- Missing ENDIF, ENDWHILE, NEXT or ENDPROCEDURE: every block must close.

**Exam technique**
- Useful built-ins: LENGTH, LEFT, RIGHT, MID, MOD(a, b) (remainder), DIV(a, b) (whole-number division), INT, RAND, NUM_TO_STR, STR_TO_NUM, and & to join strings.
- Splitting "BK07,3": find the comma position with a loop, take LEFT up to it, and RIGHT for the rest.
- Choose loops by the situation: count known = FOR; must run at least once = REPEAT; may run zero times = WHILE.`,
      questions: [
        {
          id: "as-computer-science-11-1",
          part: "11.1",
          paper: "P2",
          cmd: "State",
          marks: 4,
          stem: "The variable Place is assigned the value \"Grand Baie\".",
          q: "State the value returned by each expression.\n(a) LENGTH(Place)\n(b) MID(Place, 7, 4)\n(c) MOD(17, 5)\n(d) DIV(17, 5)",
          scheme: [
            "(a) 1 mark: 10",
            "(b) 1 mark: \"Baie\"",
            "(c) 1 mark: 2",
            "(d) 1 mark: 3",
          ],
          model: `Number the characters first: G1 r2 a3 n4 d5 (space)6 B7 a8 i9 e10.

- **(a)** 10 (the space counts as a character)
- **(b)** "Baie" (start at position 7, take 4 characters)
- **(c)** 2 (17 = 3 x 5 + **2**, MOD gives the remainder)
- **(d)** 3 (DIV gives the whole number of times 5 goes into 17)`,
        },
        {
          id: "as-computer-science-11-2",
          part: "11.3",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: `    PROCEDURE Change(BYVAL A : INTEGER, BYREF B : INTEGER)
        A ← A + 10
        B ← B + 10
    ENDPROCEDURE

    X ← 1
    Y ← 2
    CALL Change(X, Y)
    OUTPUT X, " ", Y`,
          q: "State the output of this pseudocode and explain why it is produced.",
          scheme: [
            "1 mark: output is 1 12",
            "1 mark: A is passed by value, so a copy of X is changed and X stays 1",
            "1 mark: B is passed by reference, so the address of Y is passed",
            "1 mark: the change to B changes Y itself, so Y becomes 12",
          ],
          model: `**Output: 1 12**

- A is passed **BYVAL**: the procedure gets a **copy** of X. Adding 10 changes only the copy, so **X is still 1**.
- B is passed **BYREF**: the procedure gets the **address** of Y, so B and Y are the same memory location. Adding 10 to B **changes Y to 12**.`,
        },
        {
          id: "as-computer-science-11-3",
          part: "11.3",
          paper: "P2",
          cmd: "Write",
          marks: 6,
          stem: "A school in Vacoas gives each locker a code. A valid code is exactly 6 characters long: the first 2 characters are upper case letters (A to Z) and the last 4 are digits (0 to 9), for example KB2041.",
          q: "Write pseudocode for a function IsValidCode() that takes a code as a parameter and returns TRUE if the code is valid and FALSE otherwise.",
          scheme: [
            "1 mark: function header with STRING parameter and RETURNS BOOLEAN",
            "1 mark: checks LENGTH = 6",
            "1 mark: loop through the characters / checks each character using MID(Code, Index, 1)",
            "1 mark: first two characters checked to be between \"A\" and \"Z\"",
            "1 mark: characters 3 to 6 checked to be between \"0\" and \"9\"",
            "1 mark: correct BOOLEAN returned in every case",
          ],
          model: `**Understand:** test cases: "KB2041" valid; "KB204" too short; "kB2041" lower case; "KBX041" letter where a digit should be.

**Decompose:** check the length first (if it is wrong, nothing else matters), then check each position with a different rule for positions 1 to 2 and 3 to 6.

    FUNCTION IsValidCode(Code : STRING) RETURNS BOOLEAN
        DECLARE Index : INTEGER
        DECLARE Ch : STRING
        DECLARE Valid : BOOLEAN
        Valid ← TRUE
        IF LENGTH(Code) <> 6 THEN
            Valid ← FALSE
        ELSE
            FOR Index ← 1 TO 6
                Ch ← MID(Code, Index, 1)
                IF Index <= 2 THEN
                    IF Ch < "A" OR Ch > "Z" THEN
                        Valid ← FALSE        // not an upper case letter
                    ENDIF
                ELSE
                    IF Ch < "0" OR Ch > "9" THEN
                        Valid ← FALSE        // not a digit
                    ENDIF
                ENDIF
            NEXT Index
        ENDIF
        RETURN Valid
    ENDFUNCTION

**Check:** "kB2041": "k" > "Z" in character order, so Valid becomes FALSE. "KBX041": position 3 is "X", which is > "9", so FALSE. "KB2041" passes every test and returns TRUE.`,
        },
        {
          id: "as-computer-science-11-4",
          part: "11.2",
          paper: "P2",
          cmd: "Explain",
          marks: 2,
          stem: null,
          q: "A program asks the user for a PIN and keeps asking until a 4-digit PIN is entered. Explain why a REPEAT ... UNTIL loop is more suitable than a FOR loop for this task.",
          scheme: [
            "1 mark: the number of attempts is not known in advance, so a count-controlled FOR loop cannot be used",
            "1 mark: REPEAT is post-condition, so the input happens at least once before the condition is tested",
          ],
          model: `- The number of attempts **is not known in advance**, so a count-controlled **FOR** loop does not fit.
- REPEAT ... UNTIL is a **post-condition** loop, so the PIN is **input at least once** before it is checked, which is exactly what is needed.`,
        },
        {
          id: "as-computer-science-11-5",
          part: "11.1, 11.2, 11.3",
          paper: "P2",
          cmd: "Write",
          marks: 9,
          stem: `A bike rental shop in Flic en Flac records each rental as one line in the text file Rentals.txt. Each line holds a bike ID, a comma, then the number of whole hours rented, for example:

    BK07,3
    BK12,10
    BK03,5

Bikes cost Rs 150 per hour. The file contains at least one line.`,
          q: "Write pseudocode for a procedure RentalReport() that:\n- reads every line of Rentals.txt\n- separates the bike ID and the hours\n- outputs the bike ID and the income for that rental\n- after the whole file has been read, outputs the total income and the bike ID of the rental with the most hours.",
          scheme: [
            "1 mark: file opened FOR READ and closed at the end",
            "1 mark: loop WHILE NOT EOF reading one line per iteration with READFILE",
            "1 mark: finds the position of the comma (loop with MID or equivalent)",
            "1 mark: bike ID extracted with LEFT (or MID) up to the comma",
            "1 mark: hours extracted with RIGHT (or MID) after the comma and converted with STR_TO_NUM",
            "1 mark: income = hours x 150 and output with the bike ID",
            "1 mark: total income initialised and accumulated",
            "1 mark: maximum hours and its bike ID initialised and updated",
            "1 mark: total and most used bike output after the loop",
          ],
          model: `**Step 1, understand.** Input: lines like "BK12,10". Output per line: ID and income. Output at end: total and busiest rental. Hand test with the sample: incomes 450, 1500, 750; total 2700; most hours BK12.

**Step 2, decompose.**
1. Open the file, loop until EOF, read a line.
2. Find the comma position (it is not always in the same place if hours have 1 or 2 digits).
3. ID = characters before the comma; hours = characters after it, converted to a number.
4. Income, output, add to the total.
5. Compare hours with the maximum so far.
6. After the loop: close the file and output the results.

**Step 3, pseudocode.**

    PROCEDURE RentalReport()
        CONSTANT RatePerHour = 150
        DECLARE Line : STRING
        DECLARE Pos : INTEGER
        DECLARE CommaPos : INTEGER
        DECLARE BikeID : STRING
        DECLARE Hours : INTEGER
        DECLARE Income : INTEGER
        DECLARE TotalIncome : INTEGER
        DECLARE MaxHours : INTEGER
        DECLARE MaxBike : STRING

        TotalIncome ← 0
        MaxHours ← -1
        MaxBike ← ""
        OPENFILE "Rentals.txt" FOR READ
        WHILE NOT EOF("Rentals.txt")
            READFILE "Rentals.txt", Line
            // find the comma
            CommaPos ← 0
            FOR Pos ← 1 TO LENGTH(Line)
                IF MID(Line, Pos, 1) = "," THEN
                    CommaPos ← Pos
                ENDIF
            NEXT Pos
            // split the line
            BikeID ← LEFT(Line, CommaPos - 1)
            Hours ← STR_TO_NUM(RIGHT(Line, LENGTH(Line) - CommaPos))
            // process this rental
            Income ← Hours * RatePerHour
            OUTPUT BikeID, ": Rs ", Income
            TotalIncome ← TotalIncome + Income
            IF Hours > MaxHours THEN
                MaxHours ← Hours
                MaxBike ← BikeID
            ENDIF
        ENDWHILE
        CLOSEFILE "Rentals.txt"
        OUTPUT "Total income: Rs ", TotalIncome
        OUTPUT "Most hours: ", MaxBike
    ENDPROCEDURE

**Step 4, check with a trace of the split.**

| Line | LENGTH | CommaPos | BikeID | RIGHT(...) | Hours | Income |
|---|---|---|---|---|---|---|
| BK07,3 | 6 | 5 | BK07 | "3" | 3 | 450 |
| BK12,10 | 7 | 5 | BK12 | "10" | 10 | 1500 |
| BK03,5 | 6 | 5 | BK03 | "5" | 5 | 750 |

Total 2700, most hours BK12. Matches the hand test. The 2-digit hours line is the important test: RIGHT uses LENGTH(Line) - CommaPos, so it still takes every character after the comma.`,
        },
      ],
      games: [
        {
          name: "String Surgeon",
          idea: "Students cut and stitch strings from Mauritian place names and codes using only LEFT, RIGHT, MID, LENGTH and &.",
          how: "A target appears (e.g. turn 'Grand Baie' into 'Baie'). Students drag function blocks and type the numbers. The live preview highlights the characters each call takes, with positions numbered from 1. Bonus levels split comma lines like 'BK12,10' where the comma moves.",
          teaches: "11.1 (built-in string functions, MOD, DIV, conversions)",
        },
        {
          name: "Copy or Original",
          idea: "Two parcels (variables) are sent into a procedure factory. A BYVAL parcel goes in as a photocopy; a BYREF parcel goes in for real.",
          how: "Students read a short procedure and its call, then predict the final values of every variable before the factory animation shows whether the original or the copy was changed. Later levels mix functions, local and global variables with the same name, and nested calls.",
          teaches: "11.3 (procedures, functions, BYVAL, BYREF, scope)",
        },
      ],
    },
    "12": {
      gaps: "The notes do not define white-box, black-box or stub testing, do not explain how to draw data couples and flags on a structure chart, and never show how to turn a word description into a state-transition table.",
      quick: `**Must-know definitions**
- **White-box testing**: tests the internal structure of the code, checking every path through it, with the tester able to see the code.
- **Black-box testing**: tests inputs against expected outputs without looking at the code.
- **Stub testing**: a simple dummy module (stub) stands in for a module not yet written, so the calling module can be tested.
- **Alpha testing**: by the developers in-house. **Beta testing**: by a selected group of real users outside the company. **Acceptance testing**: by the client, to check the system meets the requirements.
- **Structure chart**: data passed between modules is shown with a **data couple** (arrow with an open circle); a Boolean value is a **flag** (arrow with a filled circle).

**Common mistakes**
- Calling 15 and 66 "extreme" for a 16 to 65 range. **Extreme** is the largest and smallest **valid** value (16, 65); **boundary** tests the edge on both sides (15/16 and 65/66).
- Describing maintenance types without an example from the scenario.
- Saying waterfall "has no testing". It does; it just happens once, after coding.

**Exam technique**
- State-transition tables: Current state, Event, Next state. One row per arrow in the diagram.
- Every test in a test plan needs the **test data**, **type** and **expected result**.
- Model choice: the deciding factor is usually **how stable the requirements are**.`,
      questions: [
        {
          id: "as-computer-science-12-1",
          part: "12.1",
          paper: "P2",
          cmd: "Justify",
          marks: 4,
          stem: "IslandHop, a start-up in Grand Baie, is building a booking app for boat tours. The owners are not sure exactly what features tourists want and expect to change their minds after seeing early versions.",
          q: "Recommend whether IslandHop should use the waterfall model or an iterative model for developing the app. Justify your recommendation.",
          scheme: [
            "1 mark: recommends an iterative model (or RAD)",
            "Up to 3 marks for justification:",
            "Requirements are not clear/likely to change, and iterative cycles allow changes to be added in later versions",
            "A working version is produced early and tourists/owners can give feedback that shapes the next iteration",
            "Problems are found early in each cycle, reducing the risk of a finished product that nobody wants",
            "Waterfall needs all requirements fixed at the start and going back to an earlier stage is difficult/expensive",
          ],
          model: `**Recommendation: an iterative model.**

- IslandHop's **requirements are not fixed** and will change. An iterative model develops the app in **repeated cycles**, so new or changed features can be added in the next cycle.
- A **working version** is ready early, so the owners and tourists can **give feedback** that shapes the next version.
- Waterfall needs **all requirements agreed at the start** and each stage is finished before the next, so going back to change the design would be **slow and expensive**.`,
        },
        {
          id: "as-computer-science-12-2",
          part: "12.2",
          paper: "P2",
          cmd: "Write",
          marks: 4,
          stem: "In a structure chart, module Main calls module CalcFee. Main passes Hours (an integer) to CalcFee, and CalcFee returns Fee (a real number) to Main. Main also contains a repeated call to module PrintTicket, which is only called if a flag Paid is TRUE.",
          q: "(a) State what is represented by a diamond symbol and by a curved arrow in a structure chart. [2]\n(b) Write the pseudocode header for CalcFee, written as a function. [2]",
          scheme: [
            "(a) 1 mark: diamond = selection (a module is called only if a condition is true)",
            "(a) 1 mark: curved/semi-circular arrow = iteration (modules called repeatedly)",
            "(b) 1 mark: FUNCTION CalcFee(Hours : INTEGER)",
            "(b) 1 mark: RETURNS REAL",
          ],
          model: `**(a)**
- **Diamond**: **selection**, the module below it is only called if a condition is met (e.g. Paid is TRUE).
- **Curved arrow**: **iteration**, the modules under it are called **repeatedly**.

**(b)** One value goes in (Hours) and one comes back (Fee), so it is a function:

    FUNCTION CalcFee(Hours : INTEGER) RETURNS REAL`,
        },
        {
          id: "as-computer-science-12-3",
          part: "12.2",
          paper: "P2",
          cmd: "Complete",
          marks: 4,
          stem: `An electronic gate at a residence in Moka has four states: Locked, Unlocked, Open and Alarm. The gate starts in Locked.
- In Locked, a correct PIN changes the state to Unlocked. A wrong PIN entered for the third time changes it to Alarm.
- In Unlocked, pushing the gate changes it to Open. If 10 seconds pass without a push, it returns to Locked.
- In Open, closing the gate changes it to Locked.
- In Alarm, the guard's key resets the gate to Locked.`,
          q: "Complete a state-transition table with the columns Current state, Event and Next state, showing every transition described.",
          scheme: [
            "6 rows required; 1 mark for each correct pair of rows, max 4 (or 4 marks for all 6, 3 for 4 or 5, 2 for 3, 1 for 1 or 2):",
            "Locked, correct PIN, Unlocked",
            "Locked, third wrong PIN, Alarm",
            "Unlocked, gate pushed, Open",
            "Unlocked, 10 seconds without a push, Locked",
            "Open, gate closed, Locked",
            "Alarm, guard's key used, Locked",
          ],
          model: `Method: go through the description sentence by sentence; every "changes to" is one row.

| Current state | Event | Next state |
|---|---|---|
| Locked | Correct PIN entered | Unlocked |
| Locked | Third wrong PIN entered | Alarm |
| Unlocked | Gate pushed | Open |
| Unlocked | 10 seconds with no push | Locked |
| Open | Gate closed | Locked |
| Alarm | Guard's key used | Locked |`,
        },
        {
          id: "as-computer-science-12-4",
          part: "12.3",
          paper: "P2",
          cmd: "Give",
          marks: 4,
          stem: "A function accepts a driver's age as a whole number. Ages from 16 to 65 inclusive are accepted; all others are rejected.",
          q: "Give one example of test data for each type: normal, abnormal (erroneous), extreme and boundary. State the expected result of each test.",
          scheme: [
            "1 mark: normal, e.g. 40, accepted",
            "1 mark: abnormal/erroneous, e.g. 80 or -3 or 'abc', rejected",
            "1 mark: extreme, 16 or 65, accepted",
            "1 mark: boundary, e.g. 15 rejected and 16 accepted / 65 accepted and 66 rejected",
          ],
          model: `| Type | Test data | Expected result |
|---|---|---|
| Normal | 40 | Accepted |
| Abnormal (erroneous) | "abc" (or 80) | Rejected |
| Extreme | 65 (largest valid value) | Accepted |
| Boundary | 66 (just outside the limit) and 65 | 66 rejected, 65 accepted |

Extreme data is the largest or smallest **valid** value. Boundary data tests **both sides** of a limit.`,
        },
        {
          id: "as-computer-science-12-5",
          part: "12.3",
          paper: "P2",
          cmd: "Identify",
          marks: 6,
          stem: "IslandHop, a start-up in Grand Baie, is building a booking app for boat tours.",
          q: "(a) Identify the type of error in each case. [3]\n(i) A loop is written WHILE Seats > 0 but closed with ENDIF.\n(ii) The average rating is calculated as Total / 6 when there are 7 ratings.\n(iii) The program crashes when it divides the price by a number of passengers that is 0.\n(b) Explain the difference between alpha testing and beta testing of the app. [3]",
          scheme: [
            "(a)(i) 1 mark: syntax error",
            "(a)(ii) 1 mark: logic error",
            "(a)(iii) 1 mark: run-time error",
            "(b) 1 mark: alpha testing is carried out in-house by the developers / company staff",
            "(b) 1 mark: beta testing is carried out by a selected group of real users outside the company",
            "(b) 1 mark: alpha happens before beta / beta happens on a nearly finished version, so users find problems under real conditions and give feedback before release",
          ],
          model: `**(a)**
- (i) **Syntax error**: the code breaks the grammar rules of the language (WHILE must close with ENDWHILE).
- (ii) **Logic error**: the program runs but gives the **wrong result**.
- (iii) **Run-time error**: the program **crashes while running** (division by zero).

**(b)**
- **Alpha testing** is done **in-house** by IslandHop's own developers or staff, on an early version.
- **Beta testing** comes **after alpha**: a nearly finished version is given to a **selected group of real users** outside the company, such as some tourists and tour operators.
- Beta testers use the app in **real conditions** and report problems the developers did not think of, before the app is released.`,
        },
      ],
      games: [
        {
          name: "Test Data Archery",
          idea: "A target represents a valid range (for example 16 to 65). Students fire test data arrows and must label each shot as normal, abnormal, extreme or boundary before it lands.",
          how: "Each round sets a new rule (a range, a length, a format). Students choose a value and its type, and predict accepted or rejected. The arrow lands in the valid ring, on the edge or outside, and scores only if both the type and prediction are right. A full test plan for a round earns a bonus.",
          teaches: "12.3 (test data types, expected results, test plans)",
        },
        {
          name: "State Machine Escape Room",
          idea: "Students are trapped in a room run by a state machine (a gate, a lift, a vending machine). They escape by mapping every state and transition.",
          how: "Students press events (enter PIN, push, wait) and watch the state change. They build the state-transition table as they go. The door opens only when their table is complete and correct. A second level hands them a structure chart and asks them to write the module headers with the right parameters.",
          teaches: "12.2 (state-transition diagrams and tables, structure charts)",
        },
      ],
    },
  },
};
