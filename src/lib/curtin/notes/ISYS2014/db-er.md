An **ER (entity-relationship) diagram** is the plan of a database before any SQL.

## The pieces

- **Entity**: a thing you store data about (Student, Unit, Assessment). Becomes a table.
- **Attribute**: a fact about it (name, code, mark). Becomes a column. Underline the key.
- **Relationship**: how entities connect (a Student *enrols in* a Unit).
- **Cardinality**: how many on each side: one-to-one (1:1), one-to-many (1:N), many-to-many (M:N).
- **Participation**: must every row take part (total, a double line) or not (partial)?

## Turning it into tables

| In the diagram | In tables |
|---|---|
| entity | a table with its key |
| 1:N relationship | a foreign key on the **N** side (each mark row points to one student) |
| M:N relationship | a **junction table** with both foreign keys as its key (`enrolments(student_id, unit_code)`) |
| attribute on an M:N relationship (like the mark) | a column on the junction table |
| weak entity (no key of its own, like an assessment item inside a unit) | key = owner's key + its own partial key |

## Example: your study data

- Student 1:N Enrolment N:1 Unit, so Enrolment is the junction table of Student and Unit, with `status` and `mark` on it.
- Unit 1:N Assessment (weak: "Assignment 1" only makes sense inside a unit).
- Unit M:N Unit for requisites, which is a junction table pointing at `units` twice. That's exactly `curtin_requisites`.

## Check yourself

1. Where does the foreign key go in a 1:N relationship?
2. Why can't an M:N relationship be stored with one foreign key?
3. Draw the ER diagram of students, units and enrolments with marks.
