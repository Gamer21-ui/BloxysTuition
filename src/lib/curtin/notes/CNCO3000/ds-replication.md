## Replication

Keep copies of data on several machines for availability and speed. The hard part is keeping copies the same.

- **Primary-backup**: all writes go to one primary, which sends them to the backups.
- **Multi-primary**: any copy accepts writes; conflicts must be resolved.

## Consistency models

| Model | Promise |
|---|---|
| **Strong / linearisable** | every read sees the latest write, as if there were one copy |
| **Sequential** | everyone sees the same order of writes |
| **Causal** | writes that are causally related are seen in order |
| **Eventual** | if writes stop, all copies end up the same eventually |

Stronger means simpler to program but slower and less available.

## Quorums

With N copies, write to W of them and read from R of them. If **R + W > N**, every read overlaps at least one copy with the latest write. Example: N = 5, W = 3, R = 3.

## CAP

When a network **partition** splits the system, you must choose:

- **Consistency**: refuse requests that might return stale data, or
- **Availability**: answer anyway, maybe with stale data.

You can't have both during a partition, and partitions happen, so real systems choose per operation (a bank balance wants consistency; a like counter is fine with availability).

## Consensus

Getting several machines to agree on one value even when some fail. **Raft** (easier to understand than **Paxos**): a leader is elected, it appends commands to a log, and a command is committed once a **majority** have it. A cluster of 5 survives 2 failures.

## Check yourself

1. With N = 5 and W = 3, what's the smallest R that guarantees reads see the latest write?
2. During a partition, what does choosing availability cost?
3. How many failures can a 7-node Raft cluster survive?
