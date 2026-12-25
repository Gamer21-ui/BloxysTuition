# a-computer-science chapter 19: practice questions
Total: 32 marks. Answer every part. Marks for each part are in [brackets].

> Flacq Dolphins Swimming Club stores the 50 m times (in seconds) of its swimmers in a global array:
> 
>     DECLARE Times : ARRAY[1:40] OF REAL
> 
> NumItems holds how many times are stored.

**1.** Write a procedure, InsertionSort, that takes NumItems as a parameter and sorts the first NumItems elements of Times into ascending order using an insertion sort. **[7]**

> A student in Mahebourg is writing a note-taking app with an undo feature. Each action is stored as a string on a stack implemented with a global 1D array:
> 
>     CONSTANT MaxSize = 10
>     DECLARE Stack : ARRAY[0:9] OF STRING
>     DECLARE TopPointer : INTEGER
> 
> TopPointer is -1 when the stack is empty.

**2.** (a) Write a function, Push, that takes a string parameter, adds it to the stack if there is space, and returns TRUE if it was added or FALSE if the stack is full. [4]
(b) Write a function, Pop, that removes and returns the item on top of the stack. It returns an empty string if the stack is empty. [3] **[7]**

> The Mauritius Revenue Office searches a sorted file of 1 000 000 taxpayer records.

**3.** (a) State the worst-case time complexity, in Big O notation, of a linear search and of a binary search. [2]
(b) Explain what these complexities mean for searching the 1 000 000 records. [2] **[4]**

> This recursive function is used in a check-digit program:
> 
>     FUNCTION DigitSum(N : INTEGER) RETURNS INTEGER
>         IF N < 10 THEN
>             RETURN N
>         ELSE
>             RETURN (N MOD 10) + DigitSum(N DIV 10)
>         ENDIF
>     ENDFUNCTION

**4.** (a) Trace the call DigitSum(4729), showing each call and the value returned. [3]
(b) Identify the base case. [1]
(c) Rewrite DigitSum as an iterative function. [2] **[6]**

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

**5.** (a) State the output of an in-order traversal of the tree. [1]
(b) Write a recursive procedure, InOrder, that takes a pointer as its parameter and outputs the data in the tree using an in-order traversal. The array is called Tree, and each element has the fields LeftPointer, Data and RightPointer. [5]
(c) Explain how the call stack is used when InOrder(RootPointer) is called. [2] **[8]**

---
Real past papers and mark schemes: https://www.cambridgeinternational.org/programmes-and-qualifications/cambridge-international-as-and-a-level-computer-science-9618/past-papers/