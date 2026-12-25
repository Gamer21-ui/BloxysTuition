# Quick notes
**A Level Computer Science (9618) · Chapter 16: System software**

## Must-know definitions

- **Process**: a program that has started running (loaded in memory and being executed).
- **Running to Ready**: the time slice ends or a higher-priority process needs the CPU (interrupt). **Running to Blocked**: the process waits for an event such as I/O. **Blocked to Ready**: the event (I/O) completes. **Ready to Running**: the scheduler gives it the CPU.
- **Paging**: memory is split into fixed-size **frames**; programs into same-size **pages**; a **page table** maps pages to frames.
- **Segmentation**: memory split into variable-size **segments** matching logical parts of the program.
- **Virtual memory**: secondary storage used as if it were main memory; pages not currently needed are swapped out to disk.
- **Disk thrashing**: pages are swapped in and out so often that the processor spends more time swapping than running programs.
- **Reverse Polish notation (RPN)**: postfix notation, the operator comes after its operands, so no brackets are needed. Evaluated with a **stack**.

## Common mistakes

- Saying Blocked goes straight to Running. It must go to **Ready** first.
- Mixing up which is fixed size: **pages** are fixed, **segments** vary.
- In RPN, popping operands in the wrong order for - and /. The **first pop is the right-hand operand**.
- Thinking BNF recursion is a loop in code. It is a rule that refers to itself, which allows any length.

## Exam technique

- Waiting time = time a process spends in the Ready queue before it runs. Average = total / number of processes.
- RPN trace: draw the stack after every symbol. Operand = push. Operator = pop two, calculate, push result.
- BNF validity: say exactly which rule fails and at which character.
