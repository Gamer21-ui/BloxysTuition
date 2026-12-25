A CPU runs one simple loop, billions of times a second: **fetch, decode, execute**.

## The parts

- **Registers**: a few very fast storage slots inside the CPU, including the **program counter (PC)** (address of the next instruction) and the **instruction register**.
- **ALU** (arithmetic logic unit): adds, subtracts, ANDs, compares.
- **Control unit**: decodes each instruction and tells the other parts what to do.
- **Buses**: carry addresses and data between the CPU and memory.

## The cycle

1. **Fetch**: read the instruction at the address in the PC; add the instruction's size to the PC.
2. **Decode**: work out the operation and its operands.
3. **Execute**: do it (in the ALU, or a memory read/write, or change the PC for a jump).

## Making it faster

- **Pipelining**: overlap the stages, like a production line. While one instruction executes, the next is decoded and the one after is fetched.
- **Hazards** break the pipeline: an instruction needs a result that isn't ready yet (**data hazard**), or a branch means the fetched instructions were the wrong ones (**control hazard**). **Branch prediction** guesses which way a branch goes.
- **Multiple cores**: several CPUs on one chip, each running its own thread (connects to OS threads).

## Amdahl's law

If a fraction P of a program can run in parallel on N cores, the best speedup is **1 / ((1 - P) + P / N)**. The serial part limits everything: with P = 0.4 and N = 4, speedup is only about 1.43.

## RISC and CISC

- **RISC** (ARM, RISC-V): few, simple, fixed-size instructions. Your RedMagic phone runs ARM.
- **CISC** (x86-64): many complex, variable-length instructions. Your Ryzen 3600X and ROG laptop run x86-64.

## Check yourself

1. What's in the program counter, and when does it change?
2. Explain a control hazard with an if statement.
3. With P = 0.9 and N = 10, what's the best speedup?
