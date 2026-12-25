A **transaction** groups several changes so they happen all together or not at all.

~~~
BEGIN;
UPDATE accounts SET coins = coins - 50 WHERE id = 1;
UPDATE accounts SET coins = coins + 50 WHERE id = 2;
COMMIT;      -- or ROLLBACK; to undo both
~~~

## ACID

| Letter | Means | Without it |
|---|---|---|
| **Atomicity** | all or nothing | coins leave one account and never arrive |
| **Consistency** | constraints still hold afterwards | a mark of 140 slips in |
| **Isolation** | concurrent transactions don't see each other's half-done work | two purchases both see 100 coins and both spend them |
| **Durability** | once committed, it survives a crash | a confirmed purchase vanishes after a restart |

## Concurrency problems

- **Dirty read**: reading another transaction's uncommitted change.
- **Non-repeatable read**: reading the same row twice and getting different values.
- **Phantom read**: running the same query twice and getting new rows.
- **Lost update**: two transactions read, both change, the second overwrites the first.

Isolation levels (READ COMMITTED, REPEATABLE READ, SERIALIZABLE) trade safety for speed. Postgres defaults to READ COMMITTED.

## Locking in practice

`SELECT ... FOR UPDATE` locks the rows you read until the transaction ends, so nobody else can change them in between. The tuition site's shop uses it so a double-click can't spend coins twice; `curtin_check_answer` uses it so two quick submits can't both pay XP.

## Recovery

Databases write changes to a **write-ahead log** before the table itself (the same idea as a journaling file system in OS), so after a crash they can redo committed work and undo the rest.

## Check yourself

1. Which ACID property stops "coins left but never arrived"?
2. Describe a lost update with two people buying the last item.
3. What does `FOR UPDATE` add to a SELECT?
