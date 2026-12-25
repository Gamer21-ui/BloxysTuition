# Game plans (tutor only)
**A Level Computer Science (9618) · Chapter 19: Computational thinking and problem solving**

## Card Shuffle Sort
**Idea:** A row of playing-card swimmers' times where students physically perform insertion sort and bubble sort, with a comparison counter running.

**How it plays:** Students drag the next card left into place (insertion) or swap neighbours (bubble). The game counts comparisons and shifts and plots them against n as they replay with 5, 10 and 20 cards, so they see the O(n²) curve and how nearly sorted data makes insertion sort fast.

**Teaches:** 19.1

## Recursion Elevator
**Idea:** Each recursive call is a floor going down in a lift; return values ride the lift back up.

**How it plays:** Students are given a recursive function (digit sum, factorial, in-order traversal). They press 'call' to go down a floor, filling in the parameter on a frame card, until they hit the base case. Then they press 'return' and must type the value carried up each floor. Missing a base case makes the lift crash through the basement (stack overflow).

**Teaches:** 19.2
