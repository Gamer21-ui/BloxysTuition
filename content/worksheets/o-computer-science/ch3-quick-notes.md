# Quick notes
**O Level Computer Science (2210) · Chapter 3: Hardware**

**Must-know definitions**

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
- Storage "recommend" questions: use the scenario (portable? huge capacity? dropped often?) and compare speed, capacity, durability, portability and cost.
