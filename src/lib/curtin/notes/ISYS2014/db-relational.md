A **relational database** stores data in **tables** (relations). Each row is one thing; each column one fact about it.

## Words

| Term | Means | In your Bloxy site |
|---|---|---|
| Relation / table | a set of rows with the same columns | `profiles` |
| Tuple / row | one record | one student |
| Attribute / column | one property | `xp` |
| Domain | the allowed values of a column | `mark` 0 to 100 |

## Keys

- **Superkey**: any set of columns that identifies a row uniquely.
- **Candidate key**: a minimal superkey (remove any column and it stops being unique).
- **Primary key**: the candidate key you choose. Never null, never repeated.
- **Foreign key**: a column that must match a primary key in another table. It's how tables link, and the database refuses a foreign key that points at nothing (**referential integrity**).
- **Composite key**: a key of two or more columns, like (`user_id`, `code`) in `curtin_unit_state`.
- **Surrogate key**: a made-up id (`bigserial`, `uuid`) when no natural key is good enough.

## Integrity constraints

`NOT NULL`, `UNIQUE`, `CHECK (mark between 0 and 100)`, `PRIMARY KEY`, `FOREIGN KEY ... ON DELETE CASCADE`. Put rules in the database and they hold however the data arrives: the website, the SQL editor or a bug.

## Relational algebra (the maths under SQL)

| Operation | Symbol | SQL |
|---|---|---|
| Selection (rows) | sigma | `WHERE` |
| Projection (columns) | pi | `SELECT col1, col2` |
| Join | a bowtie | `JOIN ... ON` |
| Union, difference | the set symbols | `UNION`, `EXCEPT` |
| Cartesian product | x | `CROSS JOIN` (every row with every row) |

## Check yourself

1. Why must a primary key never be null?
2. In `curtin_unit_state`, what does the foreign key on `code` stop you doing?
3. A CROSS JOIN of a 4-row table and a 5-row table has how many rows?
