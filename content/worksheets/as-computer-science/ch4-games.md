# Game plans (tutor only)
**AS Level Computer Science (9618) · Chapter 4: Processor fundamentals**

## Fetch Relay
**Idea:** Each student (or on-screen token) is a register: PC, MAR, MDR, CIR, ACC. Values must be passed along the right bus in the right order to run a tiny program.

**How it plays:** Cards show addresses and instructions in memory. Players drag values between register boxes along address, data or control bus lanes. The game checks the order against RTN (MAR ← [PC] first). A random interrupt card appears mid-cycle and players must save registers to the stack before running the ISR.

**Teaches:** 4.1 (registers, buses, fetch-execute cycle, interrupts)

## Mask Locksmith
**Idea:** A vault door has 8 switches. Each level asks for a target pattern using only one AND, OR or XOR mask on the current pattern.

**How it plays:** The current byte and target byte are shown. Players build the mask bit by bit and pick the operation. Wrong choices show which bits were damaged. Later levels add LSL and LSR to multiply or divide the vault code.

**Teaches:** 4.3 (masks, shifts), 4.2 (instruction format)
