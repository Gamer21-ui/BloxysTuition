# Game plans (tutor only)
**A Level Computer Science (9618) · Chapter 20: Further programming**

## Class Family Tree
**Idea:** Students build an inheritance tree of Mauritian vehicles (Vehicle, Bus, Taxi, Ferry) and watch method calls travel up the tree until they find a definition.

**How it plays:** Each class card holds attributes and methods. Students drag methods into parent or child classes and mark them private or public. Then a 'call' token (for example GetFare on a Taxi object) is dropped in: it lights up the overriding method or climbs to the parent's. Breaking encapsulation (a child touching a private attribute) is rejected with an explanation.

**Teaches:** 20.1

## Exception Escape Room
**Idea:** A program walks through rooms reading files and numbers, and hidden traps (missing file, bad text, zero) try to crash it.

**How it plays:** Students place try/except 'safety nets' only around the lines that can fail and choose the right exception type for each trap. Nets in the wrong place or the wrong type let the program crash; nets around everything cost points for hiding bugs. A second level adds random-file rooms where they must SEEK to the right record number before reading.

**Teaches:** 20.2
