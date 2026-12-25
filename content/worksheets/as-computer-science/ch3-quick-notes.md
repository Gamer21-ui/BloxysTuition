# Quick notes
**AS Level Computer Science (9618) · Chapter 3: Hardware**

**Must-know definitions**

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
- Describe devices as numbered steps in order: that is how marks are given.
