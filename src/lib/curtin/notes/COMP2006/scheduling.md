When several processes are ready, the **scheduler** picks which runs next. Each algorithm is a trade-off.

## Measures

- **Turnaround time** = finish time - arrival time.
- **Waiting time** = turnaround - burst (time spent ready but not running).
- **Response time** = first time on the CPU - arrival.

Always draw a **Gantt chart** (a timeline of who runs when) before computing anything.

## The main algorithms

| Algorithm | Picks | Good | Bad |
|---|---|---|---|
| **FCFS** (first come first served) | earliest arrival | simple, fair order | short jobs stuck behind a long one (convoy effect) |
| **SJF** (shortest job first, non-preemptive) | shortest burst among the arrived | lowest average waiting time | needs to know bursts; long jobs can starve |
| **SRTF** (preemptive SJF) | shortest remaining time, re-checked on each arrival | even lower waiting | more switches, starvation |
| **Round Robin** | next in a queue, for one time quantum | good response time, fair | quantum too small = too many switches; too big = FCFS |
| **Priority** | highest priority | important work first | starvation, fixed by **aging** (raise priority while waiting) |

## Working Round Robin by hand

Keep a written queue. At the end of each quantum: add anything that arrived during it, **then** put the preempted process at the back (state which convention you use in exams). Track remaining time for each process.

## Real schedulers

Linux uses the **CFS / EEVDF** family: each process gets a fair share based on how much CPU it has had, with nice values as weights. Try `nice -n 10 yes > /dev/null &` and watch it in `top`, then `kill` it.

## Check yourself

1. Why does SJF give the lowest average waiting time?
2. What happens to Round Robin as the quantum gets very large?
3. What is aging, and which problem does it fix?
