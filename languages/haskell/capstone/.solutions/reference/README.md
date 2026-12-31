# Reference Implementation Notes

This is a complete crash finder. The eight files have about 240 lines of code, without
comments and blank lines. That's possible because the aspects did most of the work.

If you haven't finished yet, try a little longer. Most of what you'd find here is something
you'd have come up with yourself. If you have, compare your version with the notes below.

## What each file uses

### [`M1Load.hs`](Capstone/M1Load.hs): aspects 04 and 06

`assigned` is a fold over the statements that carries the variables with a value. With
`foldM`, each step can also stop with a reason. The code never checks whether an earlier step
failed, because `Either` does that.

### [`M2Unknowns.hs`](Capstone/M2Unknowns.hs): aspects 01, 02, 04, 06 and 07

This is the center of the tool, and it's one instance with four functions.

- `ExceptT Cond (StateT World Tree)` reads from the inside out: choices, each with its own
  world, and a way to stop. Because `ExceptT` is outside, a path that stops keeps its world.
- `branch` looks like code that runs once: get an answer, look at the world, go on. The tree
  underneath makes it run twice.
- Nothing is copied when a path forks, and nothing can leak from one side to the other. The
  store is a value (aspect 01), so both sides share the old one.
- `possible` is a function inside `World`. That's how milestone 5 can add a solver later
  without a change in this file.

### [`M3Paths.hs`](Capstone/M3Paths.hs): aspect 03

`paths` describes a tree that may be endless, and doesn't care. `crashes` picks an order. How
much of the tree exists in the end depends on how much of that list somebody reads. In most
languages these three concerns end up in one loop.

### [`M4Solve.hs`](Capstone/M4Solve.hs): aspects 03 and 04

`judge` calls `evalIn`, the evaluator from aspect 04, at the type `Interval`. The same function
runs programs on numbers. `solve` builds a tree of boxes and takes its first answer, exactly
as `bisect` does for one range.

Conditions that are always true in a box are left out below it. That's not only faster. It
also makes `widest` ignore inputs that don't matter anymore.

### [`M5Prune.hs`](Capstone/M5Prune.hs): aspect 01

One line of code, and it's function composition. The explorer and the solver don't know about
each other.

For each new condition, this solves the whole list again. Real tools remember earlier
solutions, and first try whether one of them still works. That would be a good exercise.

### [`M6Confirm.hs`](Capstone/M6Confirm.hs): aspects 07 and 08

A prediction is a plain pair, which any code can make up. `Finding Confirmed` can only come
from `confirm`, which runs the program. So a bug in the first five milestones can cost you a
crash, but it can't put a false one into the report.

### [`M7Trust.hs`](Capstone/M7Trust.hs): aspect 05

The laws take the tool as an argument. That's the only reason why they can be tested on broken
tools. The oracle, `slowly`, shares no code with the tool, so they can't both be wrong in the
same way.

### [`M8Parallel.hs`](Capstone/M8Parallel.hs): aspect 08

Each answer carries its level, and sorting by level turns the order of `dfs` into the order of
`bfs`. `sortOn` keeps equal items in order, so left still comes before right.

`f a` is inside the leaf. `dfsWith` works out a leaf in the worker that found it, so that's
where the solving and the replay happen.

## Known limits

- Ranges are wrong once a number passes 2^63. See milestone 7 in the
  [capstone's README](../../README.md).
- A formula can double with every round of a loop, and so can the time it takes.
- A replay has no time limit. After a wrong prediction, it may run forever.
