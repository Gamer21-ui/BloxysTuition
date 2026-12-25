**Normalisation** removes repeated facts, so each fact is stored once and can't disagree with itself.

## The problems it fixes (anomalies)

Imagine one big table: `(student_id, student_name, unit_code, unit_title, mark)`.

- **Update anomaly**: rename a unit and you must change every row for it; miss one and the data disagrees.
- **Insert anomaly**: you can't add a new unit until someone enrols in it.
- **Delete anomaly**: delete the last enrolment and you lose the unit's title too.

## Functional dependencies

A -> B means "if you know A, you know B". Here: `student_id -> student_name`, `unit_code -> unit_title`, `(student_id, unit_code) -> mark`.

## The normal forms

| Form | Rule | Fix in the example |
|---|---|---|
| **1NF** | every cell holds one value, no repeating groups | no "units: COMP2006, COMP2002" lists in a cell |
| **2NF** | 1NF, and no column depends on only **part** of a composite key | `student_name` depends only on `student_id`: move it to `students` |
| **3NF** | 2NF, and no column depends on another **non-key** column | if `unit_title` -> `faculty`, move faculty out too |
| **BCNF** | every determinant is a candidate key | stricter 3NF for tricky composite keys |

Result: `students(student_id, name)`, `units(code, title)`, `enrolments(student_id, code, mark)`.

A memory line: every non-key column depends on **the key, the whole key, and nothing but the key**.

## When not to normalise

Read-heavy reports sometimes **denormalise** on purpose (store a total to avoid recomputing it). This Curtin section does the opposite: XP totals are *computed* from events, because correctness matters more than a tiny speed-up.

## Check yourself

1. Which anomaly stops you adding a unit nobody has enrolled in yet?
2. Which normal form does a partial dependency break?
3. Normalise `orders(order_id, customer_id, customer_email, item, price)` to 3NF.
