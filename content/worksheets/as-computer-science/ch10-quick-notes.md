# Quick notes
**AS Level Computer Science (9618) · Chapter 10: Data types and structures**

**Must-know definitions**

- **Record**: a user-defined data type that groups several fields of **different data types** under one identifier.
- **Array**: a fixed number of elements of the **same data type**, accessed by an **index**. A 2D array is accessed as Grid[Row, Column].
- **Stack**: LIFO; one **top pointer**. **Queue**: FIFO; **front** and **rear** pointers. **Linked list**: each node holds data and a **pointer** to the next node; a **start pointer** marks the first node and a **null pointer** marks the end.

**Common mistakes**

- Choosing INTEGER for a phone number. Use STRING: it is not used in arithmetic and may start with 0 or +.
- Thinking POP deletes the data. Only the **pointer** moves; the old value stays in the array until it is overwritten.
- Opening a file FOR WRITE when the data should be added to the end. WRITE **overwrites**; use APPEND.
- Reading past the end of a file: loop WHILE NOT EOF(FileName).

**Exam technique**

- Array of records: DECLARE Repairs : ARRAY[1:100] OF RepairRecord, then Repairs[Index].Phone.
- Linear search: use a WHILE loop with a Found flag or index so it **stops early** when the item is found, and return a value such as -1 if it is not found.
- Improved bubble sort: a NoSwaps flag ends the sort early when a whole pass makes no swaps.
- Always check **full** before push/enqueue and **empty** before pop/dequeue.
