An operating system does two jobs at once:

1. **Referee**: it shares the hardware (CPU, memory, disks, network) between many programs safely.
2. **Translator**: it gives programs simple building blocks (processes, files, sockets) instead of raw hardware.

## Kernel mode and user mode

The CPU has (at least) two modes:

- **User mode**: your programs. Can't touch hardware or other programs' memory.
- **Kernel mode**: the OS kernel. Can do anything.

A program asks the kernel for help with a **system call** (`read`, `write`, `fork`, `open`...). The call switches the CPU into kernel mode, the kernel checks the request, does it, and switches back. You used system calls all through the C weeks; now you're looking at the other side.

## Interrupts

Hardware gets the CPU's attention with an **interrupt** (a key press, a disk finishing, the timer ticking). The CPU pauses what it's doing, runs the kernel's handler, then carries on. The **timer interrupt** is what lets the OS take the CPU back from a program that never gives it up: that's the base of time sharing.

## Kinds of kernel

| Kind | Idea | Example |
|---|---|---|
| Monolithic | everything (drivers, file systems) in one big kernel | Linux |
| Microkernel | minimal kernel, the rest as user-mode services | MINIX, seL4 |
| Hybrid | in between | Windows, macOS |

Your Bazzite PC runs a Linux (monolithic) kernel. Try `uname -r` to see its version.

## Try it

- `strace ls` shows every system call `ls` makes. Count how many there are.
- `cat /proc/cpuinfo` and `cat /proc/meminfo`: the kernel shows its view of the hardware as files.

## Check yourself

1. Why can't a user program just write to the disk directly?
2. What makes the CPU switch into kernel mode?
3. Which interrupt lets the OS share the CPU fairly?
