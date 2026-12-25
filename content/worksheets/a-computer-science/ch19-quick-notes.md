# Quick notes
**A Level Computer Science (9618) · Chapter 19: Computational thinking and problem solving**

## Must-know definitions

- **Big O notation**: describes how the time (or memory) an algorithm needs **grows as the size of the data (n) grows**, usually for the worst case.
- Linear search **O(n)**; binary search **O(log n)**; bubble sort and insertion sort **O(n²)** worst case; accessing an array element **O(1)**.
- **Stack**: LIFO (last in, first out); one pointer to the top. **Queue**: FIFO (first in, first out); front and rear pointers (circular queue reuses space).
- **Linked list**: nodes holding data and a **pointer to the next node**; a start pointer and a free list. **Binary search tree**: each node has a left pointer (smaller values) and right pointer (larger values).
- **Recursion**: a subroutine defined in terms of itself, with a **base case** (stops) and a **general case** (calls itself, moving towards the base case).
- **Stack frame**: on each call, the **return address, parameters and local variables** are pushed onto the call stack; they are popped when the call returns (**unwinding**).

## Common mistakes

- Insertion sort loops that read Array[0] when the position reaches the start. Guard the loop with a flag or check the position first.
- Forgetting to check for **stack full** before push and **stack empty** before pop (or queue full/empty).
- A recursive function with no base case, or a general case that does not get closer to it, causes **stack overflow**.
- Writing a recursive procedure that forgets to RETURN the value of the recursive call.

## Exam technique

- Paper 4: test the edge cases on purpose: empty structure, full structure, one item, item not found.
- Recursion trace: draw each call on a new line going down, then write the returned values coming back up.
- Use the null pointer value given in the question (often -1) and say what it means in a comment.
