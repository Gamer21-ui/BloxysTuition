SQL is how you ask a relational database questions. These examples use tables like your study data.

## The query, in the order SQL actually runs it

~~~
SELECT   u.code, avg(e.mark) AS avg_mark     -- 5. pick columns
FROM     enrolments e                        -- 1. start from a table
JOIN     units u ON u.code = e.unit_code     -- 2. combine
WHERE    e.mark IS NOT NULL                  -- 3. filter rows
GROUP BY u.code                              -- 4. make groups
HAVING   avg(e.mark) >= 60                   -- 4b. filter groups
ORDER BY avg_mark DESC                       -- 6. sort
LIMIT    5;                                  -- 7. cut
~~~

That order explains a common error: you can't use a SELECT alias in WHERE, because WHERE runs first.

## Joins

| Join | Keeps |
|---|---|
| `INNER JOIN` | only rows with a match on both sides |
| `LEFT JOIN` | every row of the left table; right side NULL when there's no match |
| `RIGHT JOIN` / `FULL JOIN` | the mirror / both sides |
| `CROSS JOIN` | every combination |

`LEFT JOIN` plus `WHERE right.id IS NULL` finds things with **no** match: units with no enrolments.

## NULL

NULL means "unknown". `NULL = NULL` is not true (it's unknown), so test with `IS NULL`. Aggregates like `avg` skip NULLs; `count(*)` counts rows, `count(mark)` counts non-null marks.

## Changing data

~~~
INSERT INTO units(code, title) VALUES ('COMP2006', 'Operating Systems');
UPDATE enrolments SET mark = 85 WHERE student_id = 1 AND unit_code = 'COMP2006';
DELETE FROM enrolments WHERE status = 'withdrawn';
~~~

Always write the WHERE before you run an UPDATE or DELETE. (Your Supabase even refuses one without a WHERE inside site functions.)

## Check yourself

1. Why can't `WHERE avg(mark) > 60` work, and what do you use instead?
2. Write a query listing units that nobody is enrolled in.
3. What's the difference between `count(*)` and `count(mark)`?
