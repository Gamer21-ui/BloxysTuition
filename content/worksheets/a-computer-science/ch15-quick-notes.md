# Quick notes
**A Level Computer Science (9618) · Chapter 15: Hardware and virtual machines**

## Must-know definitions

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
- Full adder: Sum = A XOR B XOR Cin, Carry out = A.B + Cin.(A XOR B). It can be built from two half adders and an OR gate.
