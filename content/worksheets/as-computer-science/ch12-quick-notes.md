# Quick notes
**AS Level Computer Science (9618) · Chapter 12: Software development**

**Must-know definitions**

- **White-box testing**: tests the internal structure of the code, checking every path through it, with the tester able to see the code.
- **Black-box testing**: tests inputs against expected outputs without looking at the code.
- **Stub testing**: a simple dummy module (stub) stands in for a module not yet written, so the calling module can be tested.
- **Alpha testing**: by the developers in-house. **Beta testing**: by a selected group of real users outside the company. **Acceptance testing**: by the client, to check the system meets the requirements.
- **Structure chart**: data passed between modules is shown with a **data couple** (arrow with an open circle); a Boolean value is a **flag** (arrow with a filled circle).

**Common mistakes**

- Calling 15 and 66 "extreme" for a 16 to 65 range. **Extreme** is the largest and smallest **valid** value (16, 65); **boundary** tests the edge on both sides (15/16 and 65/66).
- Describing maintenance types without an example from the scenario.
- Saying waterfall "has no testing". It does; it just happens once, after coding.

**Exam technique**

- State-transition tables: Current state, Event, Next state. One row per arrow in the diagram.
- Every test in a test plan needs the **test data**, **type** and **expected result**.
- Model choice: the deciding factor is usually **how stable the requirements are**.
