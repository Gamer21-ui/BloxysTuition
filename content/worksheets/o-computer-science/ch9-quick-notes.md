# Quick notes
**O Level Computer Science (2210) · Chapter 9: Databases**

**Must-know definitions**

- **Field**: one column, holding one item of data about every record. **Record**: one row, holding all the data about one item.
- **Primary key**: a field that holds a **unique** value for each record, so each record can be identified.
- **Data types** used in 2210 databases: text/alphanumeric, character, Boolean, integer, real, date/time.
- **SQL keywords** you must know: SELECT, FROM, WHERE, ORDER BY (ASC or DESC), SUM, COUNT, AND, OR.

**Common mistakes**

- Counting the header row as a record.
- Choosing a primary key such as Name or Category that **repeats** (or could repeat).
- Making a phone number or ID like "M001" an integer. Use **text**: it has letters or leading zeros and is not used in calculations.
- Writing WHERE Category = Pain without quotes. Text values need quotes; numbers and TRUE/FALSE do not.
- In "give the output" questions, showing fields that were not in the SELECT line, or forgetting the ORDER BY.

**Exam technique**

- Write SQL on separate lines: SELECT, FROM, WHERE, ORDER BY, then end with a semicolon.
- For output questions: (1) find the rows that pass the WHERE, (2) keep only the SELECT fields, (3) sort by ORDER BY. Tick rows on the table as you go.
- SELECT COUNT(field) counts records; SELECT SUM(field) adds a numeric field. Both can use WHERE.
