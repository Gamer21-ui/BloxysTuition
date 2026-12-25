# Quick notes
**A Level Computer Science (9618) · Chapter 13: Data representation**

## Must-know definitions

- **User-defined data type**: a data type built by the programmer from existing types, when the built-in types cannot model the data.
- **Non-composite type**: defined without reference to other types (enumerated, pointer). **Composite type**: built from other types (record, set, class).
- **Pointer**: a variable that stores the **memory address** of another variable. In Cambridge pseudocode: TYPE TIntPtr = ^INTEGER, MyPtr ← @Number, Value ← MyPtr^.
- **Hashing algorithm**: a calculation on the **record key** that gives the **address** (location) where the record is stored.
- **Collision**: two different keys hash to the same address.
- **Normalised floating point**: the mantissa starts 0.1 (positive) or 1.0 (negative), giving the **maximum precision** for the bits available and a unique representation.

## Common mistakes

- Saying a sequential file is "in the order records arrived". That is **serial**. Sequential = in **key order**.
- Forgetting the exponent is also **two's complement**, so 1110 is -2, not 14.
- Normalising by shifting the mantissa but not changing the exponent (shift left n places = subtract n from the exponent).
- "More mantissa bits gives more range." No: mantissa = **precision**, exponent = **range**.

## Exam technique

- Floating point: write the place values above the mantissa (-1 . 1/2 1/4 1/8 ...), convert the exponent first, then move the binary point.
- To get a negative normalised number: find the positive mantissa, then two's complement it, then check it starts 1.0.
- File questions: always link the method to the **use** (batch processing of all records vs fast lookup of one record).
