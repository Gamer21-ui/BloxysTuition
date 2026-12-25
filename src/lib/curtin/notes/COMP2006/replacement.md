When a page fault happens and every frame is full, the OS must choose a **victim** page to evict. A good choice means fewer future faults.

## The algorithms

| Algorithm | Evicts | Notes |
|---|---|---|
| **FIFO** | the page loaded longest ago | simple; can suffer **Belady's anomaly** (more frames, more faults) |
| **OPT** (optimal) | the page not needed for the longest time in the future | the best possible, but needs the future, so it's a benchmark |
| **LRU** | the page used longest ago | close to OPT in practice; costly to track exactly |
| **Clock** (second chance) | goes round the frames; skips pages with the reference bit set (clearing it) | a cheap LRU approximation, used by real systems |

## Working it by hand

Make a table: one column per reference, one row per frame, and mark F under each fault.

- **FIFO**: a hit changes nothing. The victim is the oldest load.
- **LRU**: on a hit, the page becomes the newest. The victim is the one whose last use is furthest back.
- **OPT**: look ahead in the string; evict the page whose next use is furthest away (or never).

Count the first loads into empty frames as faults too.

## Thrashing

If processes have fewer frames than the pages they actively use (their **working set**), they fault constantly and spend more time swapping than running. The CPU looks idle, so a naive OS starts *more* processes, making it worse. The fix is fewer processes or more memory per process.

## Check yourself

1. Why can't an OS actually use OPT?
2. What is Belady's anomaly, and which algorithm can show it?
3. What is thrashing, and why does adding processes make it worse?
