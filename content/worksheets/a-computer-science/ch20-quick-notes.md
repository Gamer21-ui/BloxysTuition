# Quick notes
**A Level Computer Science (9618) · Chapter 20: Further programming**

## Must-know definitions

- **Programming paradigm**: a style or way of approaching programming (low-level, imperative/procedural, object-oriented, declarative).
- **Encapsulation**: attributes and methods are combined in a class, and attributes are made **private** so they can only be changed through the class's methods (getters/setters).
- **Inheritance**: a **subclass (child)** takes the attributes and methods of a **superclass (parent)** and can add its own.
- **Polymorphism**: a method with the **same name** behaves differently depending on the class of the object (a subclass **overrides** the parent's method).
- **Containment (aggregation)**: a class contains objects of another class as attributes (a Ferry **has** Passengers), not "is a".
- **Declarative programming**: the programmer states **facts and rules**; the language finds answers to a **goal** (query) by matching. Prolog: constants start lowercase, variables start Uppercase.
- **Addressing modes**: **immediate** (the operand is the value), **direct** (the operand is the address of the value), **indirect** (the operand is an address that holds the address of the value), **indexed** (address = operand + index register IX), **relative** (address = current instruction address + offset).
- **Exception**: an unexpected event at **run time** that would stop the program (file not found, division by zero, wrong data type). **Exception handling** catches it and runs recovery code instead of crashing.

## Common mistakes

- Making attributes PUBLIC "so the subclass can see them". Keep them PRIVATE and use methods or SUPER.
- Confusing inheritance ("is a") with containment ("has a").
- In Prolog, writing variables in lowercase: then they are constants and the query fails.
- Saying exception handling fixes syntax errors. It deals with **run-time** errors only.

## Exam technique

- Paper 4: write the constructor first, then getters/setters, then other methods. Test every method from a main program.
- Prolog: list results in the order the facts appear in the program.
- Exceptions: say which line could fail and why, put only that code in the TRY block, and give the user a useful message.
