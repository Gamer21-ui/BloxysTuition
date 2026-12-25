# Quick notes
**AS Level Computer Science (9618) · Chapter 8: Databases**

**Must-know definitions**

- **Candidate key**: any attribute (or set of attributes) that could uniquely identify every record; the one chosen is the **primary key**.
- **Foreign key**: an attribute in one table that is the **primary key of another table**, used to create a relationship.
- **Referential integrity**: every foreign key value must match an existing primary key value, so you cannot add a lesson for a student who does not exist, or delete a student who still has lessons.
- **Data dictionary**: stores **metadata**: table names, field names, data types, field sizes, validation rules, keys and relationships.
- **Partial dependency**: a non-key attribute depends on only **part** of a composite key (removed for 2NF). **Non-key dependency**: a non-key attribute depends on another non-key attribute (removed for 3NF).

**Common mistakes**

- Leaving a many-to-many relationship in the final design. Add a **link table** whose key is made of both foreign keys.
- Text values in SQL without quotes: WHERE TeacherID = 'T03', not = T03.
- Forgetting the ON condition in an INNER JOIN, which joins every row with every row.

**Exam technique**

- SQL data types used in 9618: CHARACTER, VARCHAR(n), BOOLEAN, INTEGER, REAL, DATE, TIME.
- Add a foreign key with FOREIGN KEY (Field) REFERENCES Table(Field).
- Normalisation answers: write each table as TABLE(**Key**, Field, Field) and say which dependency each step removes.
