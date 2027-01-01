# Haskell Capstone — Crash Finder

**Status: built, in `languages/haskell/capstone/`.** This is the brief it was written from,
with what we learned on the way. Where this file and the capstone disagree, the capstone is
right. Check it with `python3 .bootstrap/haskell/gates.py capstone`.

A small symbolic executor. Give it a program and it works out, without being told any
inputs, which inputs make the program crash. Then it runs the program on those inputs to
prove it.

```
input len, off;
if (len < 64) {
  if (off < 64) {
    end = off + len;
    assert(end <= 64);
  }
}
```

```
Crash confirmed: len = 23, off = 42
  assert(end <= 64) failed
```

Both checks look reasonable, but nobody checked the sum. The tool finds that by treating
`len` and `off` as unknowns, following every path, and solving for the inputs that lead
to the failed assertion.

## Why this capstone

**It needs every aspect.** The student has already built most of the parts. The capstone
is where they turn out to be the same tool.

| Aspect | What it contributes |
|--------|---------------------|
| 01 Equations | `Store v`, now holding formulas |
| 02 Data | The language, and `opposite` for the branch not taken |
| 03 Laziness | The endless tree of paths, and searching it |
| 04 Type classes | Running on formulas (to explore) and on ranges (to solve) |
| 05 Laws | Checking the tool against brute force |
| 06 Effects as values | The parser, and paths as a monad |
| 07 Many meanings | `exec`, unchanged, on a new machine |
| 08 Guarantees | Only reproduced crashes can be reported, and parallel search |

**It shows what the paradigm is for.** Elsewhere, a symbolic executor is a second
interpreter that must be kept in step with the first. Here it's the *same* interpreter
from aspect 07 with a different machine. Loops give infinitely many paths, which laziness
turns into an ordinary data structure.

**It is useful to a vulnerability researcher.** This is the core idea of KLEE and angr.
It pairs with the Clojure capstone, which builds the idea behind CodeQL.

**It isn't another evaluator.** The evaluator was finished in aspect 07. This is what you
can do once it doesn't care what kind of values it runs on.

## The 8 milestones

Each has its own tests and can be run separately.

### Milestone 1 — Load a program

`load` parses source text and rejects programs that read a variable before assigning it,
naming the variable. *Uses 06/10.*

### Milestone 2 — A machine with unknowns

A new `Machine` whose values are `Expr`. An input's value is just its own name. When a
condition can't be decided, both branches continue, and each records the condition it
assumed. `exec` doesn't change. *Uses 07/07, 07/10, 04/10, 02/08.*

Tests: `x = a + 1; y = x * 2` leaves `y` as a formula in `a`. One `if` on an unknown
gives two paths with opposite conditions.

### Milestone 3 — Every path, as a tree

`paths` gives the tree of all paths, including those that crash. A loop on an unknown
makes it endless. Tests take the first few paths from an endless tree, and find a crash
that sits beside an endless loop: `bfs` reaches it and `dfs` never does. *Uses 03/09.*

Every branch must add a level to the tree, even one whose condition is already known.
Otherwise a loop like `while (0 == 0)` hangs the search before it can be cut off.

### Milestone 4 — Solve for the inputs

`solve` takes a range for the inputs and a list of conditions, and finds values that meet
them all, or reports that none exist. It extends `bisect` to several variables: work out
each condition on whole ranges, drop a box when any condition is definitely false, and
otherwise split a range that an open condition depends on. *Uses 03/10, 04/09.*

Tests include `a * b == 60491` (one solution up to order), `a * b == 65521` (none, since
it is prime), and four inputs with a fixed sum in increasing order.

### Milestone 5 — Skip impossible paths

Drop a branch as soon as its conditions can't all hold. The results don't change, but
programs with loops become practical.

### Milestone 6 — Confirm and report

`findCrashes` solves each crashing path, runs the program on the *ordinary* machine with
the inputs it found, and keeps only crashes that really happen. The types from 08/08 make
it impossible to report one that wasn't confirmed. *Uses 07/08, 08/08.*

Test: the program at the top of this file, and one whose crash needs 11 trips round a
loop *and* a solution to `key * key == 7 * n + 4`.

### Milestone 7 — Show that it can be trusted

The student writes two laws and runs them on random programs:

- Every crash it finds is real.
- It misses none. With inputs limited to 0–15, try all 256 pairs by brute force and
  compare.

As in aspect 05, their laws are graded against broken versions of the tool. *Uses 05/09.*

### Milestone 8 — Use every core

Explore in parallel with the pool from 08/09. The same crashes must be found with one
worker or eight. *Uses 08/10.*

## What we learned while building it

**A tool that passes its laws can still be wrong.** At the fixed seed, both laws of
milestone 7 held for the reference. On thousands of other programs, one failed: `a = a * a`
in a loop passes 2^63, the ends of the ranges wrap around, and the solver drops or keeps the
wrong boxes. The replay stops false reports, but nothing stops a missed crash. The README
shows students an example, because it's the best argument for laws in the whole course.

**Formulas can explode.** `a = a + a` in a loop doubles the formula in each round. So tests
that run the tool on random programs skip those whose numbers or formulas get too large. See
`isTame` in `languages/haskell/test/Tame.hs`. Without it, a correct solution could fail
because it happens to choose other inputs than the reference.

**Try a second correct solution.** All milestones were also run with a solver that searches
the other way round, a machine without monad transformers, and a parallel search without
`dfsWith`. That found a hidden dependency: `paths` only compiled because the reference's
milestone 2 imported an instance. Do the same after a larger change.

**Hooks between milestones.** Milestone 5 can't change milestone 2's file, since
`--use-solutions` swaps whole files. That's why `World` has a function `possible` from the
start, which always says yes until there's a solver.

## Tests

One test module per milestone. All must pass on the reference and fail on the starter.
Every test has a 10-second limit, which matters most in milestones 3 and 5, where a small
mistake means searching forever.

Students' own modules from the aspects are used by default. `--use-solutions` swaps in
the reference versions, so an old bug can't block the capstone.

## Out of scope

Listed in the capstone README as "Where to go next":

- Fixed-width integers. Overflow bugs are the obvious next step.
- Arrays, pointers and memory.
- Functions and calls.
- A real solver such as Z3. The student's solver is for learning, and it only handles
  small ranges.
- Smarter search orders, such as favouring code that hasn't been covered yet.
