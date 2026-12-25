# Answer scheme
**A Level Computer Science (9618) · Chapter 16: System software**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Calculate [5 marks]
*P3 style, syllabus 16.1*

> Three processes arrive in the Ready queue at time 0 in the order P1, P2, P3. Their CPU burst times are P1 = 8 ms, P2 = 4 ms, P3 = 2 ms.

(a) Calculate the average waiting time if the scheduler uses first come first served (FCFS). [2]
(b) Calculate the average waiting time if the scheduler uses shortest job first (SJF). [2]
(c) State one drawback of shortest job first. [1]

**Mark points**

- (a) 1 mark: waiting times 0, 8, 12
- 1 mark: average = 20 / 3 = 6.67 ms (accept 6.7)
- (b) 1 mark: order P3, P2, P1 with waiting times 0, 2, 6 (P3 = 0, P2 = 2, P1 = 6)
- 1 mark: average = 8 / 3 = 2.67 ms (accept 2.7)
- (c) 1 mark: long processes may wait indefinitely (starvation) / burst times must be known or estimated in advance

**Model answer**

**(a) FCFS**, run in arrival order P1, P2, P3:

- P1 waits 0 ms, runs 0 to 8
- P2 waits 8 ms, runs 8 to 12
- P3 waits 12 ms, runs 12 to 14
Average = (0 + 8 + 12) / 3 = **6.67 ms**

**(b) SJF**, run shortest first P3, P2, P1:

- P3 waits 0 ms, runs 0 to 2
- P2 waits 2 ms, runs 2 to 6
- P1 waits 6 ms, runs 6 to 14
Average = (0 + 2 + 6) / 3 = **2.67 ms**

**(c)** A long process can be **starved**: if short jobs keep arriving it may never get the CPU. (Also, the OS must estimate burst times before they are known.)

## 2. Explain [3 marks]
*P3 style, syllabus 16.1*

A process can be in the running, ready or blocked state. Explain why a process moves:
(a) from running to blocked [1]
(b) from blocked to ready [1]
(c) from running to ready [1]

**Mark points**

- (a) 1 mark: it needs to wait for an event / resource, e.g. an I/O operation such as reading from disk or keyboard input
- (b) 1 mark: the event it was waiting for has completed, e.g. the I/O has finished
- (c) 1 mark: its time slice has ended / it is interrupted (pre-empted) so another process, e.g. a higher-priority one, can use the CPU

**Model answer**

(a) **Running to blocked**: the process requests an **I/O operation** (for example reading a file) and cannot continue until it finishes, so it gives up the CPU.

(b) **Blocked to ready**: the **I/O operation has completed**, so the process can continue and joins the ready queue to wait for the CPU.

(c) **Running to ready**: its **time slice has ended** (or an interrupt pre-empts it for a higher-priority process), so the scheduler moves it back to the ready queue.

## 3. Describe [6 marks]
*P3 style, syllabus 16.1*

> Shanti's laptop has 8 GB of RAM. She opens a video editor, a browser with many tabs and a game at the same time.

(a) Describe how virtual memory using paging allows all three programs to run. [4]
(b) Explain what is meant by disk thrashing and why it may happen on Shanti's laptop. [2]

**Mark points**

- (a) Max 4 from:
- 1 mark: secondary storage (disk/SSD) is used as an extension of RAM
- 1 mark: programs are divided into fixed-size pages; RAM into frames of the same size
- 1 mark: only the pages currently needed are kept in RAM
- 1 mark: a page table maps each page to a frame / records whether the page is in RAM
- 1 mark: when a needed page is not in RAM (page fault), a page in RAM is swapped out to disk (using a page replacement algorithm) and the needed page swapped in
- (b) 1 mark: pages are swapped between RAM and disk so frequently that the processor spends most of its time swapping and little time running programs
- 1 mark: because the three large programs together need far more memory than 8 GB, so pages swapped out are soon needed again

**Model answer**

**(a)** The OS uses part of the **disk as virtual memory**, so the programs can need more memory than the 8 GB of RAM. Each program is split into fixed-size **pages** and RAM into **frames** of the same size. Only the pages currently being used are loaded into frames; the rest stay on disk. A **page table** records which frame each page is in. When a program needs a page that is not in RAM (a **page fault**), the OS picks a page to remove using a page replacement algorithm, writes it to disk if needed, and loads the required page into the free frame.

**(b)** **Disk thrashing** is when pages are swapped in and out so often that the processor spends **more time swapping than executing** programs, so everything slows down. On Shanti's laptop the editor, browser and game together need much more than 8 GB, so a page that is swapped out is needed again almost straight away.

## 4. State [5 marks]
*P3 style, syllabus 16.2*

> A booking code is defined by these Backus-Naur Form rules:
> 
>     <digit>  ::= 0|1|2|3|4|5|6|7|8|9
>     <letter> ::= A|B|C|D
>     <code>   ::= <letter><digit> | <letter><code>

(a) For each string, state whether it is a valid <code>. Give a reason for each invalid one.
    (i) AB7   (ii) A12   (iii) E5 [3]
(b) The rules are changed so a code is exactly one letter followed by one or more digits. Rewrite the rule for <code>. You may add one new rule. [2]

**Mark points**

- (a)(i) 1 mark: valid (A followed by <code> B7)
- (ii) 1 mark: invalid, only one digit is allowed at the end / after the first digit no more characters are allowed
- (iii) 1 mark: invalid, E is not a <letter>
- (b) 1 mark: a recursive rule for one or more digits, e.g. <number> ::= <digit> | <digit><number>
- 1 mark: <code> ::= <letter><number>

**Model answer**

Thinking path: <code> is recursive. It is either a letter then one digit (stop), or a letter then another <code>. So a code is **one or more letters followed by exactly one digit**.

**(a)**

- (i) **AB7: valid.** A is a <letter>, then B7 is <letter><digit>, which is a <code>.
- (ii) **A12: invalid.** After A the rest must be a <code>, which must start with a letter, but 1 is a digit. (Only one digit can appear, at the end.)
- (iii) **E5: invalid.** E is not in the <letter> rule (only A to D).

**(b)**

    <number> ::= <digit> | <digit><number>
    <code>   ::= <letter><number>

The new <number> rule calls itself, so it allows one or more digits.

## 5. Show [6 marks]
*P3 style, syllabus 16.2*

(a) Convert the infix expression (A + B) * (C - D) into Reverse Polish notation. [2]
(b) A = 6, B = 4, C = 9 and D = 7. Show how a stack is used to evaluate your RPN expression. Show the contents of the stack after each symbol is read. [4]

**Mark points**

- (a) 1 mark: A B + seen as a unit and C D - as a unit
- 1 mark: A B + C D - * fully correct
- (b) 1 mark: push 6, push 4, then + pops both and pushes 10
- 1 mark: push 9, push 7
- 1 mark: - pops 7 then 9 and pushes 9 - 7 = 2 (correct order)
- 1 mark: * pops 2 and 10, pushes 20; final answer 20

**Model answer**

**(a)** Brackets first: (A + B) becomes A B +, (C - D) becomes C D -. Then the * acts on both results:

~~~
A B + C D - *
~~~

**(b)** Rule: operand, push. Operator, pop two (first pop = right operand), calculate, push the result.

| Symbol read | Action | Stack (bottom to top) |
|---|---|---|
| A (6) | push | 6 |
| B (4) | push | 6, 4 |
| + | pop 4, pop 6, 6 + 4 = 10, push | 10 |
| C (9) | push | 10, 9 |
| D (7) | push | 10, 9, 7 |
| - | pop 7, pop 9, 9 - 7 = 2, push | 10, 2 |
| * | pop 2, pop 10, 10 * 2 = 20, push | 20 |

The single value left on the stack is the answer: **20**. Check with infix: (6 + 4) * (9 - 7) = 10 * 2 = 20.
