# Capstone: Crash Finder

Give this tool a program, and it works out which inputs make the program crash. Then it runs
the program on those inputs to prove it.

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
$ ./check --run capstone/programs/missing-check.txt
Crash confirmed: len = 23, off = 42
  assert(end <= 64) failed
```

Both checks look reasonable, but nobody checked the sum. Nothing here was guessed or fuzzed.
The tool treats `len` and `off` as unknowns, follows every path, and solves for inputs that
lead to the failed assert. That's **symbolic execution**, the idea behind KLEE and angr.

## Why this capstone exists

You've already built most of it. The capstone is where the parts turn out to be one tool.

The Clojure capstone applied rules to facts until nothing new appeared. That's how CodeQL
finds bugs, by reading a program. This one finds them by *running* it, on inputs that it
doesn't know.

| Aspect | What it contributes |
|--------|---------------------|
| 01 Programs as Equations | The store, which now holds formulas |
| 02 Data That Can't Be Wrong | The language, and `opposite` for the branch that wasn't taken |
| 03 Compute Only What's Needed | An endless tree of paths, and ways to search it |
| 04 Behavior Chosen by Type | One evaluator, for formulas (to explore) and for ranges (to solve) |
| 05 Laws, Not Examples | Checking the tool against brute force |
| 06 Effects Are Values | The parser, and a machine that can go two ways |
| 07 One Program, Many Meanings | The interpreter. **You won't change a line of it.** |
| 08 Types as Guarantees | Only a crash that really happened can be reported. Several cores |

In most languages, a symbolic executor is a second interpreter that has to be kept in step
with the first. Here it's the same `exec` on a new machine. And loops give endlessly many
paths, which would normally need a work list, a scheduler and saved states. Here they're a
data structure.

## The 8 milestones

| # | File | What you build |
|---|------|----------------|
| 1 | [`M1Load.hs`](starter/Capstone/M1Load.hs) | Reject programs that read a variable too early |
| 2 | [`M2Unknowns.hs`](starter/Capstone/M2Unknowns.hs) | A machine that doesn't know its inputs |
| 3 | [`M3Paths.hs`](starter/Capstone/M3Paths.hs) | Every path as a tree, and the crashes in it |
| 4 | [`M4Solve.hs`](starter/Capstone/M4Solve.hs) | A solver for several inputs |
| 5 | [`M5Prune.hs`](starter/Capstone/M5Prune.hs) | Skip the paths that no input can take |
| 6 | [`M6Confirm.hs`](starter/Capstone/M6Confirm.hs) | Predict a crash, replay it, report it |
| 7 | [`M7Trust.hs`](starter/Capstone/M7Trust.hs) | Two laws that say what "it works" means |
| 8 | [`M8Parallel.hs`](starter/Capstone/M8Parallel.hs) | The same crashes, on several cores |

Milestones 1 and 4 don't need any other. The rest build on the ones before.

## Working on the capstone

Edit the files in [`starter/Capstone/`](starter/Capstone/). Run everything from
`languages/haskell/`:

```bash
./check capstone/3                    # one milestone
./check capstone                      # all of them, summary only
./check --ghci capstone/3             # open GHCi with your milestone 3 loaded
./check --use-solutions capstone/3    # with the reference version of everything before it
```

The tests use your own modules from the aspects. If an old bug gets in the way,
`--use-solutions` swaps in the reference version of every exercise and every earlier
milestone.

Each starter has the types of its functions. You decide on everything else, including which
helpers you need.

When all milestones pass, you have a tool that you can run on a file:

```bash
./check --run capstone/programs/secret-key.txt
```

[`programs/`](programs/) has a few to start with. Write your own, in the grammar from 06/10.
Your solver may find other inputs than the ones in this README. That's fine, as long as they
crash the program.

### Milestone 1: Load a program

`load` reads a text and checks that the program can never read a variable that has no value
yet. If it can, name the first such variable. The rest of the tool can then rely on it.

A variable that's assigned on only one side of an `if` may have no value after it. The same
goes for one that's only assigned inside a loop, because the loop may not run.

```
$ ./check --ghci capstone/1
ghci> load "input n; if (n < 1) { x = 1; } y = x;"
Left (Unassigned "x")
```

"First" means in the order in which the program would run: the left side of an operator
before the right side, and a condition before its blocks.

`wellScoped` from 05/09 answers the same question with yes or no. This one needs a reason,
so think about which type can carry it through the statements. There's a fold whose steps can
fail. Search Hoogle for its type: `(b -> a -> m b) -> b -> [a] -> m b`.

### Milestone 2: A machine with unknowns

In 07/10, the machine followed every path but forgot all values. Here, a value is a formula:
after `x = a + 1; y = x * 2;`, `y` holds `(a + 1) * 2`. Write an instance of `Machine` whose
`Value` is `Expr`, and `explore`, which runs `exec` on it.

A path now has a `World`: its store, and the conditions it has assumed so far. This is what
must be true of your tree:

- Every decision is a `Fork`, with "true" on the left, as in 07/10, even if the answer is
  known. Otherwise `while (0 == 0) { }` would hang the search before anyone could cut it off.
- `assumed` says what must be true of the *inputs* to get here, oldest first. After
  `x = a + 1;`, what do you know about `a` on each side of `if (x < 5)`? You don't have to
  simplify it.
- A comparison of two plain numbers says nothing about the inputs, so it isn't assumed.
- A side that no input can reach is `Dead`. Sometimes the condition alone tells you that. If
  it doesn't, ask `possible`, which says whether a list of conditions can be true together.
  Which list do you have to give it?

A failed assert ends its path. Give the condition as it was written, because that's what a
person will look for.

The monad from 07/10 is a good start. When it works, think about what forking a path would
cost in C, where the store is a block of memory that both sides want to write to.

### Milestone 3: Every path, as a tree

`paths` runs a whole program, with each input holding its own name (`unknowns` from 04/10).
`crashes` lists the paths that end in a failed assert, shortest first. Now the example from
07/10 comes with conditions:

```
$ ./check --ghci capstone/3
ghci> :add Capstone.M1Load A04.Ex08Render
ghci> import Capstone.M1Load
ghci> import Capstone.M3Paths
ghci> import A04.Ex08Render
ghci> Right p = load "input n; i = 0; while (i < n) { i = i + 1; } assert(i != 3);"
ghci> map (map render . conditions) (take 1 (crashes (paths (const True) p)))
[["0 < n","1 < n","2 < n","n <= 3"]]
```

That's no longer a guess. It says exactly which `n` crashes.

There may be endlessly many paths, and one that never ends right beside a crash. If you
search in the right order, neither is a problem.

### Milestone 4: Solve for the inputs

`solve` gets a range for each input and a list of conditions. It finds values that make them
all true, or says that there are none.

Start with `judge`. It works out both sides of a condition on whole ranges, with `evalIn`,
and says `Always`, `Never` or `Unsure`. One call can rule out millions of inputs.

Then extend 03/10 from one range to several, which together make a *box*. There, you had one
question and one range to split. Now there are several of both. When can you drop a box? When
are any values from it an answer? And if you have to split, does it matter which range? One of
the tests has nine inputs that no condition mentions. With the wrong choice, it never ends.

```
$ ./check --ghci capstone/4
ghci> import A02.Ex08Expressions
ghci> bytes = Interval 0 255
ghci> solve [("a", bytes), ("b", bytes)] [Rel Eq (Arith Mul (Var "a") (Var "b")) (Lit 60491)]
Just [("a",241),("b",251)]
```

### Milestone 5: Skip impossible paths

This is the smallest milestone, and the one that changes the most. `paths` asks a function
whether some conditions can all be true, and `solve` can tell. Put them together. (`isJust`,
from `Data.Maybe`, turns a `Maybe` into yes or no.)

Ten `if`s in a row on `n < 1`, `n < 2` and so on have 1024 paths. Now there are 11. And if
`n` is at most 40, the endless tree of `while (i < n) { i = i + 1; }` has 41 paths and ends.

The explorer still doesn't know that there's a solver.

### Milestone 6: Confirm and report

A path with conditions is only a prediction. To turn it into a finding, solve for inputs and
run the program on them, with the ordinary machine from 07/08. The types from 08/08 make
sure that you can't leave out that step.

- `predict` gives the inputs in the order in which the program lists them. An input that no
  condition mentions still needs a value.
- `predictions` looks at most this many decisions deep. Use `cutoff`.
- `findCrashes` gives one finding for each assert, because nobody wants to read about the
  same bug 40 times. Two asserts with the same condition count as one.

`mapMaybe` (from `Data.Maybe`) and `nubBy` (from `Data.List`) are useful here.

### Milestone 7: Show that it can be trusted

A tool like this can be wrong in two ways. It can report a crash that isn't one, and it can
miss one. Write a law for each:

- `everyCrashIsReal`: each prediction breaks the assert that it names.
- `noCrashIsMissed`: every assert that some inputs break is among the predictions. There are
  two inputs from 0 to 15, so you can try all 256 pairs.

As in 05/10, your laws are tested too. They have to accept your tool, catch several broken
ones, and leave alone a tool that only makes the *other* kind of mistake.

`realCrash` is given. It runs a program on some inputs, and gives up after `smallDepth`
decisions. Don't use `runOrdinary` in a law. With the wrong inputs, a program may never end.
`conjoin` (from `Test.QuickCheck`) turns a list of properties into one.

**What the laws found.** The tests leave out programs with very large numbers. Without that,
the law fails for the reference solution too. A program's numbers wrap around at 2^63, and
the ends of a range do the same, but then it isn't the right range anymore. Try these two:

```
$ ./check --run capstone/programs/overflow.txt
Crash confirmed: a = 235
  assert(0 <= b) failed
$ ./check --run capstone/programs/missed.txt
No crash found, with inputs from 0 to 255 and at most 150 decisions.
```

The first is a real overflow bug. `b` is `a` to the power of 8, and it became negative. The
second is wrong: the program crashes with `a = 100`. A bad prediction doesn't matter, because
the replay catches it (or never ends). A missed crash goes unnoticed. That's what a law is
for.

### Milestone 8: Use every core

`dfsWith` from 08/10 searches a tree with several workers, but it gives the answers from left
to right. You want what's nearest first, as `bfs` does.

`bfsWith` also gets a function to use on every answer. Solving and replaying are the
expensive part, so make sure that the *workers* do it, and not whoever reads the list later.

The result must be the same with one worker or eight. If it depends on who finished first,
nobody can reproduce a report.

## If a test takes 10 seconds

Then it stops, and it probably would never have ended. The usual reasons:

- **Milestone 2 or 3:** a known condition didn't get its own `Fork`, or `crashes` looks at
  the whole tree before it gives the first answer.
- **Milestone 4:** look at which range you split.
- **Milestone 5:** when do you ask `possible`, and about which conditions?
- **Milestone 7:** a law runs a program with `runOrdinary`.

## When you're stuck

There's a complete version in [`.solutions/reference/`](.solutions/reference/), checked into
git and not hidden. Its [README](.solutions/reference/README.md) says which aspect each part
comes from. The dot is a nudge, not a lock.

## Where to go next

None of this is needed, and all of it is real:

- **Fixed-width integers.** Make overflow part of the language, with 8-bit or 32-bit
  numbers, and make the ranges handle it. This is the obvious next step for finding real
  bugs, and it fixes `missed.txt`.
- **Share formulas.** `a = a + a` in a loop doubles the formula in every round. KLEE stores
  each part only once.
- **Arrays, pointers and memory.** What does it mean to read `buf[n]` if `n` is a formula?
- **Functions and calls.** Then you have programs worth testing.
- **A real solver.** Yours is for learning, and only good for small ranges. Write the
  conditions as SMT-LIB text, and let [Z3](https://github.com/Z3Prover/z3) solve them.
- **Better search orders.** `bfs` is fair but slow to get deep. Prefer paths that reach code
  you haven't covered yet. You have a coverage machine.
- **The real tools.** [KLEE](https://klee-se.org) works on C, and
  [angr](https://angr.io) on binaries. You'll recognize the words in their documentation:
  path constraints, state forking, search strategies.
