Computers are built from **logic gates**, and gates from transistors.

## The gates

| Gate | Output is 1 when | C operator |
|---|---|---|
| AND | both inputs are 1 | `&` |
| OR | at least one is 1 | one bar (bitwise or) |
| NOT | the input is 0 | `~` |
| XOR | the inputs differ | `^` |
| NAND | not both are 1 | |
| NOR | neither is 1 | |

NAND on its own can build every other gate (it's **universal**), so chips are often made mostly of NAND gates.

## Boolean algebra

Useful laws for simplifying circuits:

- A + 0 = A, A . 1 = A (+ is OR, . is AND)
- A + A' = 1, A . A' = 0 (A' is NOT A)
- **De Morgan**: (A . B)' = A' + B' and (A + B)' = A' . B'

Karnaugh maps (K-maps) are a picture-based way to find the simplest expression for a truth table.

## Circuits that do arithmetic

- A **half adder** adds two bits: sum = A XOR B, carry = A AND B.
- A **full adder** adds two bits and a carry in. Chain n full adders and you get an n-bit adder (a **ripple-carry adder**).
- A **multiplexer** picks one of several inputs using select lines; the CPU uses them everywhere to route data.

## Memory from gates

Feed a gate's output back into its input and it can **remember**: an SR latch, then a D flip-flop that stores one bit on each clock edge. Registers are rows of flip-flops.

## Check yourself

1. Write the truth table for XOR.
2. Use De Morgan to rewrite NOT (A OR B).
3. What two gates make a half adder?
