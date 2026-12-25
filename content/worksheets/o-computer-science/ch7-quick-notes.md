# Quick notes
**O Level Computer Science (2210) · Chapter 7: Algorithm design and problem-solving**

**Must-know definitions**

- **Decomposition** splits a system into **inputs, processes, outputs and storage**, then into smaller sub-systems.
- **Extreme data**: the **largest and smallest values that are accepted** (for 1 to 40: 1 and 40).
- **Boundary data**: for each end of the range, the value that is accepted **and** the value just outside that is rejected (for 1 to 40: 1 and 0, 40 and 41).
- **Abnormal data**: data that should be **rejected** (for 1 to 40: 75, -3, "ten").
- **Validation**: an automatic check that data is **reasonable/sensible** before it is accepted. **Verification**: checking data has been **copied or entered correctly** (double entry, visual check).
- **Linear search**: checks each item in order until the item is found or the end of the list is reached.

**Common mistakes**

- Saying validation checks data is **correct**. A valid age of 15 could still be the wrong age.
- In trace tables, writing a value in every row. Only write a value when it **changes**, and show every output.
- Off-by-one loop limits: a loop to Index < 50 never checks element 50.

**Exam technique**

- "Identify and correct the error": quote the line, then write the full corrected line.
- Writing an algorithm: initialise totals and counters **before** the loop; output **after** it.
- Bubble sort for full marks: nested loops (or REPEAT with a flag), compare neighbours, swap with Temp, and a **Swapped** flag to stop early.
