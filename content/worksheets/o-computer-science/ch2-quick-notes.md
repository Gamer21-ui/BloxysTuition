# Quick notes
**O Level Computer Science (2210) · Chapter 2: Data transmission**

**Must-know definitions**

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
- Packet switching: benefits are no single route needed and busy routes can be avoided; drawbacks are packets arriving **out of order** and needing to be reassembled.
