Every process thinks it has its own memory starting at address 0. These are **virtual addresses**; the hardware (the MMU) translates them to **physical addresses** in RAM, using tables the OS sets up.

## Paging

Memory is cut into fixed-size blocks:

- virtual memory into **pages**,
- physical memory into **frames** of the same size (often 4 KB).

A virtual address splits into a **page number** and an **offset**:

- offset bits = log2(page size); 4 KB = 2^12, so 12 bits;
- page number = the rest. With 32-bit addresses, 32 - 12 = 20 bits.

The **page table** maps page number to frame number. The offset is copied unchanged.

Example: 4 KB pages, virtual address 0x3A7F. Offset = 0xA7F (low 12 bits), page = 0x3. If the table says page 3 is in frame 9, the physical address is 0x9A7F.

## Why paging

- No **external fragmentation**: any free frame fits any page.
- Processes can't see each other's memory (each has its own table).
- Pages can be on disk until needed (**virtual memory** and **demand paging**).

## The cost, and the fixes

A flat page table for 32-bit addresses and 4 KB pages has 2^20 entries, about 4 MB per process. Two fixes:

- **Multilevel page tables**: a table of tables, only creating the parts actually used.
- **TLB** (translation lookaside buffer): a small, fast cache of recent translations. A TLB hit skips the table walk.

Effective access time with a TLB: EAT = hit ratio x (TLB + memory) + miss ratio x (TLB + 2 x memory), for a single-level table.

## Page faults

If a page isn't in RAM, the MMU raises a **page fault**: the OS finds a free frame (or evicts one, see page replacement), loads the page from disk, updates the table and restarts the instruction.

## Check yourself

1. With 8 KB pages, how many offset bits are there?
2. Why does paging remove external fragmentation?
3. What does the TLB cache, and why does it help?
