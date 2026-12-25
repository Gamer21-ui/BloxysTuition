# Answer scheme
**A Level Computer Science (9618) · Chapter 19: Computational thinking and problem solving**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Write program code [7 marks]
*P4 style, syllabus 19.1*

> Flacq Dolphins Swimming Club stores the 50 m times (in seconds) of its swimmers in a global array:
> 
>     DECLARE Times : ARRAY[1:40] OF REAL
> 
> NumItems holds how many times are stored.

Write a procedure, InsertionSort, that takes NumItems as a parameter and sorts the first NumItems elements of Times into ascending order using an insertion sort.

**Mark points**

- 1 mark: procedure header with parameter and correct ENDPROCEDURE
- 1 mark: outer loop from the 2nd element to NumItems
- 1 mark: store the current element in a temporary variable and set the position to the element before it
- 1 mark: inner loop that continues while position is valid and the element at position is greater than the stored item
- 1 mark: shifts elements one place to the right / up
- 1 mark: decrements position inside the inner loop
- 1 mark: inserts the stored item at position + 1 after the inner loop
- Max 7. Accept equivalent code in Python, Java or VB

**Model answer**

**Step 1, understand.** Input: the array and how many items. Output: the same array, smallest time first. Hand test: [5.2, 3.1, 4.0] must become [3.1, 4.0, 5.2].

**Step 2, decompose.** Insertion sort treats the left part as already sorted. For each next item: (1) remember it, (2) shift bigger items in the sorted part one place right, (3) drop the item into the gap.

**Step 3, pseudocode.** I use a Boolean flag so the loop never looks at Times[0], which does not exist.

~~~
PROCEDURE InsertionSort(NumItems : INTEGER)
    DECLARE Index, Position : INTEGER
    DECLARE ItemToInsert : REAL
    DECLARE Placed : BOOLEAN
    FOR Index ← 2 TO NumItems
        ItemToInsert ← Times[Index]          // item to place
        Position ← Index - 1                 // last item of sorted part
        Placed ← FALSE
        WHILE Position >= 1 AND NOT Placed
            IF Times[Position] > ItemToInsert THEN
                Times[Position + 1] ← Times[Position]   // shift right
                Position ← Position - 1
            ELSE
                Placed ← TRUE
            ENDIF
        ENDWHILE
        Times[Position + 1] ← ItemToInsert   // drop into the gap
    NEXT Index
ENDPROCEDURE
~~~

**Step 4, trace** with [5.2, 3.1, 4.0]:

| Index | ItemToInsert | Array after pass |
|---|---|---|
| 2 | 3.1 | 5.2 shifts right, 3.1 goes to position 1: [3.1, 5.2, 4.0] |
| 3 | 4.0 | 5.2 shifts right, 3.1 is not bigger so stop: [3.1, 4.0, 5.2] |

Boundary check: if NumItems = 1 the FOR loop does not run, which is correct (one item is already sorted).

**Python** (0-indexed list):

~~~
def insertion_sort(times, num_items):
    for index in range(1, num_items):
        item = times[index]
        position = index - 1
        while position >= 0 and times[position] > item:
            times[position + 1] = times[position]
            position -= 1
        times[position + 1] = item
~~~

(Python's 'and' stops early, so times[-1] is never compared.)

## 2. Write program code [7 marks]
*P4 style, syllabus 19.1*

> A student in Mahebourg is writing a note-taking app with an undo feature. Each action is stored as a string on a stack implemented with a global 1D array:
> 
>     CONSTANT MaxSize = 10
>     DECLARE Stack : ARRAY[0:9] OF STRING
>     DECLARE TopPointer : INTEGER
> 
> TopPointer is -1 when the stack is empty.

(a) Write a function, Push, that takes a string parameter, adds it to the stack if there is space, and returns TRUE if it was added or FALSE if the stack is full. [4]
(b) Write a function, Pop, that removes and returns the item on top of the stack. It returns an empty string if the stack is empty. [3]

**Mark points**

- (a) 1 mark: function header with STRING parameter, RETURNS BOOLEAN
- 1 mark: checks if the stack is full (TopPointer = MaxSize - 1, or 9)
- 1 mark: if not full, increments TopPointer then stores the item at Stack[TopPointer]
- 1 mark: returns TRUE when added and FALSE when full
- (b) 1 mark: checks for empty stack (TopPointer = -1) and returns empty string
- 1 mark: stores Stack[TopPointer] in a local variable
- 1 mark: decrements TopPointer and returns the stored item

**Model answer**

**Understand.** A stack is LIFO: the last action done is the first one undone. TopPointer always points at the top item; -1 means empty and 9 means full (indexes 0 to 9).

**Decompose.** Push: check full, move the pointer up, store. Pop: check empty, read the top, move the pointer down, return.

~~~
FUNCTION Push(NewAction : STRING) RETURNS BOOLEAN
    IF TopPointer = MaxSize - 1 THEN
        RETURN FALSE                      // stack full
    ELSE
        TopPointer ← TopPointer + 1       // move up first
        Stack[TopPointer] ← NewAction
        RETURN TRUE
    ENDIF
ENDFUNCTION

FUNCTION Pop() RETURNS STRING
    DECLARE TopItem : STRING
    IF TopPointer = -1 THEN
        RETURN ""                         // stack empty
    ELSE
        TopItem ← Stack[TopPointer]
        TopPointer ← TopPointer - 1
        RETURN TopItem
    ENDIF
ENDFUNCTION
~~~

**Check.** Start with TopPointer = -1. Push "type A": pointer 0, Stack[0] = "type A". Pop: returns "type A", pointer -1. Pop again: returns "" (empty case). Ten pushes fill indexes 0 to 9; the 11th returns FALSE.

**Python:**

~~~
MAX_SIZE = 10
stack = [""] * MAX_SIZE
top_pointer = -1

def push(new_action):
    global top_pointer
    if top_pointer == MAX_SIZE - 1:
        return False
    top_pointer += 1
    stack[top_pointer] = new_action
    return True

def pop():
    global top_pointer
    if top_pointer == -1:
        return ""
    top_item = stack[top_pointer]
    top_pointer -= 1
    return top_item
~~~

## 3. Explain [4 marks]
*P3 style, syllabus 19.1*

> The Mauritius Revenue Office searches a sorted file of 1 000 000 taxpayer records.

(a) State the worst-case time complexity, in Big O notation, of a linear search and of a binary search. [2]
(b) Explain what these complexities mean for searching the 1 000 000 records. [2]

**Mark points**

- (a) 1 mark: linear search O(n)
- 1 mark: binary search O(log n)
- (b) 1 mark: linear search may need up to 1 000 000 comparisons / time grows in direct proportion to the number of records
- 1 mark: binary search halves the records each time, so needs at most about 20 comparisons (2^20 is just over 1 000 000) / time grows very slowly as records are added

**Model answer**

**(a)** Linear search: **O(n)**. Binary search: **O(log n)**.

**(b)** O(n) means the worst-case time grows **in direct proportion** to the number of records: a linear search might check all **1 000 000** records. O(log n) means each comparison **halves** the records left, so a binary search needs at most about **20** comparisons, because 2^20 is just over one million. Doubling the file to 2 000 000 records adds only one more comparison.

## 4. Trace [6 marks]
*P4 style, syllabus 19.2*

> This recursive function is used in a check-digit program:
> 
>     FUNCTION DigitSum(N : INTEGER) RETURNS INTEGER
>         IF N < 10 THEN
>             RETURN N
>         ELSE
>             RETURN (N MOD 10) + DigitSum(N DIV 10)
>         ENDIF
>     ENDFUNCTION

(a) Trace the call DigitSum(4729), showing each call and the value returned. [3]
(b) Identify the base case. [1]
(c) Rewrite DigitSum as an iterative function. [2]

**Mark points**

- (a) 1 mark: calls DigitSum(4729), DigitSum(472), DigitSum(47), DigitSum(4) in that order
- 1 mark: DigitSum(4) returns 4, then 7 + 4 = 11, 2 + 11 = 13
- 1 mark: final value 9 + 13 = 22
- (b) 1 mark: IF N < 10 THEN RETURN N / when N is a single digit
- (c) 1 mark: loop while N > 0 adding N MOD 10 to a running total
- 1 mark: N ← N DIV 10 inside the loop and the total returned

**Model answer**

**(a)** Going down (each call waits for the next):

| Call | N MOD 10 | Next call |
|---|---|---|
| DigitSum(4729) | 9 | DigitSum(472) |
| DigitSum(472) | 2 | DigitSum(47) |
| DigitSum(47) | 7 | DigitSum(4) |
| DigitSum(4) | base case | returns 4 |

Coming back up (unwinding the stack): DigitSum(47) returns 7 + 4 = 11, DigitSum(472) returns 2 + 11 = 13, DigitSum(4729) returns 9 + 13 = **22**.

**(b)** The base case is **IF N < 10 THEN RETURN N**: a single digit is its own digit sum, so no further call is made.

**(c)** Thinking path: the recursion peels off the last digit (MOD 10) and passes on the rest (DIV 10). A loop can do the same with a running total.

~~~
FUNCTION DigitSumIter(N : INTEGER) RETURNS INTEGER
    DECLARE Total : INTEGER
    Total ← 0
    WHILE N > 0
        Total ← Total + (N MOD 10)   // add last digit
        N ← N DIV 10                 // remove last digit
    ENDWHILE
    RETURN Total
ENDFUNCTION
~~~

Check: 4729 gives 9, 11, 13, 22 then N = 0 so it stops. N = 0 returns 0, the same as the recursive version.

## 5. Write program code [8 marks]
*P4 style, syllabus 19.2*

> A fruit stall in Port Louis keeps product names in a binary search tree stored in an array of records. -1 is the null pointer. RootPointer = 0.
> 
> | Index | LeftPointer | Data | RightPointer |
> |---|---|---|---|
> | 0 | 1 | Mango | 2 |
> | 1 | 3 | Fig | 4 |
> | 2 | 5 | Papaya | -1 |
> | 3 | -1 | Banana | -1 |
> | 4 | -1 | Lychee | -1 |
> | 5 | -1 | Orange | -1 |

(a) State the output of an in-order traversal of the tree. [1]
(b) Write a recursive procedure, InOrder, that takes a pointer as its parameter and outputs the data in the tree using an in-order traversal. The array is called Tree, and each element has the fields LeftPointer, Data and RightPointer. [5]
(c) Explain how the call stack is used when InOrder(RootPointer) is called. [2]

**Mark points**

- (a) 1 mark: Banana, Fig, Lychee, Mango, Orange, Papaya
- (b) 1 mark: procedure header with INTEGER pointer parameter
- 1 mark: checks pointer is not -1 (base case: do nothing for a null pointer)
- 1 mark: recursive call with Tree[Pointer].LeftPointer
- 1 mark: outputs Tree[Pointer].Data after the left call
- 1 mark: recursive call with Tree[Pointer].RightPointer after the output
- (c) 1 mark: each call pushes a stack frame holding the return address and the parameter (pointer) value
- 1 mark: when a call reaches a null pointer it returns, its frame is popped and execution continues from the saved return address in the previous call

**Model answer**

**(a)** In-order means left subtree, node, right subtree, which for a binary search tree gives alphabetical order: **Banana, Fig, Lychee, Mango, Orange, Papaya**.

**(b) Thinking path.** In-order on any node is: do the whole left side, print me, do the whole right side. The left and right sides are smaller trees, so the procedure can call itself. The base case is a null pointer (-1): there is nothing there, so do nothing.

~~~
PROCEDURE InOrder(Pointer : INTEGER)
    IF Pointer <> -1 THEN                        // base case: -1 means empty
        CALL InOrder(Tree[Pointer].LeftPointer)  // whole left subtree
        OUTPUT Tree[Pointer].Data                // this node
        CALL InOrder(Tree[Pointer].RightPointer) // whole right subtree
    ENDIF
ENDPROCEDURE
~~~

Trace start: InOrder(0) calls InOrder(1), which calls InOrder(3), which calls InOrder(-1) (does nothing), outputs Banana, calls InOrder(-1), returns. Back in InOrder(1) it outputs Fig, then InOrder(4) outputs Lychee, and so on.

**Python** (each node as [left, data, right]):

~~~
def in_order(pointer):
    if pointer != -1:
        in_order(tree[pointer][0])
        print(tree[pointer][1])
        in_order(tree[pointer][2])
~~~

**(c)** Each time InOrder is called, a **stack frame** holding the **return address** and the value of **Pointer** is **pushed** onto the call stack, so every call remembers which node it is on. When a call meets a null pointer it ends, its frame is **popped**, and execution carries on from the saved return address in the call below, with that call's own Pointer value restored.
