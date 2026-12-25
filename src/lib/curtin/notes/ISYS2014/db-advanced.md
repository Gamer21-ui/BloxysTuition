## Subqueries

A query inside a query:

~~~
SELECT name FROM students
WHERE id IN (SELECT student_id FROM enrolments WHERE mark >= 90);
~~~

`EXISTS (subquery)` is true if the subquery returns any row, often clearer and faster than IN for "has at least one".

## Views

A **view** is a saved query you can use like a table: `CREATE VIEW unit_averages AS SELECT ...`. It hides complexity and can limit which columns people see.

## Window functions

They compute across rows **without** collapsing them into groups:

~~~
SELECT day, xp,
       sum(xp) OVER (ORDER BY day)                    AS running_total,
       rank()  OVER (ORDER BY xp DESC)                AS best_days,
       avg(xp) OVER (ORDER BY day ROWS 6 PRECEDING)   AS seven_day_avg
FROM daily_xp;
~~~

Your tuition leaderboards could be written with `rank() OVER (...)`.

## Indexes

An **index** (usually a B-tree) lets the database find rows without reading the whole table, like a book's index.

- Index the columns you filter and join on (`user_id` everywhere in this app).
- Primary keys and UNIQUE columns get an index automatically.
- Each index slows down writes a little and takes space, so don't index everything.
- `EXPLAIN ANALYZE SELECT ...` shows whether a query uses an index (**Index Scan**) or reads everything (**Seq Scan**).

## Stored functions and triggers

Postgres functions (like `curtin_check_answer`) keep rules next to the data. A **trigger** runs a function automatically on INSERT, UPDATE or DELETE (for example to stamp `updated_at`).

## Check yourself

1. Rewrite the IN subquery above with EXISTS.
2. What does a window function do that GROUP BY can't?
3. Why not put an index on every column?
