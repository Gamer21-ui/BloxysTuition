# Game plans (tutor only)
**AS Level Computer Science (9618) · Chapter 8: Databases**

## Key Keeper
**Idea:** Students guard a database. Records try to enter tables, and some break referential integrity or duplicate a primary key.

**How it plays:** A record card slides towards a table. Students let it in or block it, and must name the rule when blocking (duplicate primary key, foreign key with no match, deleting a parent with children). A score multiplier grows with each correct reason.

**Teaches:** 8.1 (keys, relationships, referential integrity)

## Split the Table
**Idea:** A messy unnormalised table of a Mauritian shop's orders must be cut into 3NF tables using scissors and glue tools.

**How it plays:** Students drag columns into new tables, pick primary keys and draw relationship lines. At each stage the game flags remaining repeating groups, partial dependencies or non-key dependencies in red. A final SQL challenge asks them to write the JOIN that rebuilds the original view.

**Teaches:** 8.1 (normalisation, E-R), 8.3 (SQL JOIN)
