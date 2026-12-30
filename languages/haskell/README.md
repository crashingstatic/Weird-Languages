# Haskell Module

This module teaches type-driven design, purity and lazy evaluation through Haskell. In
the languages you use now, a function's type tells you what goes in and what comes out.
In Haskell it also tells you whether the function can touch the outside world. That one
rule changes how you design, test and debug.

One small programming language runs through the whole module. Most aspects end by adding a
piece to it, and later aspects import the piece you wrote. In the capstone, the pieces
become a tool that reads a program and works out which inputs will crash it.

> **This module is still being written.** Aspect 01 is ready. The others are planned, and
> their folders say so.

## Prerequisites

- An undergraduate CS degree or equivalent systems knowledge.
- About three years of professional experience in C-family languages.
- Comfort with closures, recursion, hash tables and unit tests.
- A terminal with `bash`, and a text editor.

You don't need any Haskell, and you don't need to have done the Clojure module.

## Setting up

There's no student container for this module yet, so install the tools directly. On
Windows, use WSL. So far this has only been tested on Linux.

1. Install [GHCup](https://www.haskell.org/ghcup/), the Haskell installer. It lists any
   system packages you need first.
2. Install the versions this course uses:

   ```bash
   ghcup install ghc 9.10.3
   ghcup install cabal 3.16.1.0
   ghcup set cabal 3.16.1.0
   ```

3. From this folder (`languages/haskell/`), run the first test:

   ```bash
   ./check 01/01
   ```

The first run downloads and builds the test libraries, which can take a few minutes.
After that, a run takes about a second. The test should **fail**, because you haven't
written anything yet.

## Running tests

```bash
./check 01/03                   # one exercise
./check 01                      # a whole aspect, summary only
./check --use-solutions 01/06   # with the reference version of every earlier exercise
./check --ghci 01/03            # open GHCi with the exercise loaded
```

Use `--use-solutions` when an exercise builds on an earlier one of yours that isn't
working yet. You'll need it from aspect 02 on, if at all.

Each test stops after 10 seconds, so an endless loop can't hang your terminal.

### Trying things out

GHCi is Haskell's interactive prompt. Load an exercise and call its functions:

```
$ ./check --ghci 01/03
ghci> countWhere even [1, 2, 4]
2
ghci> :type countWhere
countWhere :: (a -> Bool) -> [a] -> Int
ghci> :reload
```

`:reload` picks up your latest changes, `Ctrl+C` stops something endless, and `:quit`
leaves.

## Module structure

[SYLLABUS.md](SYLLABUS.md) describes each aspect. The short version:

| # | Aspect | SICP | Status |
|---|--------|------|--------|
| 01 | [Programs as Equations](01-programs-as-equations/) | 1.1–1.3 | Ready |
| 02 | [Data That Can't Be Wrong](02-data-that-cant-be-wrong/) | 2.1, 2.3 | Planned |
| 03 | [Compute Only What's Needed](03-compute-only-whats-needed/) | 3.5, 4.2 | Planned |
| 04 | [Behavior Chosen by Type](04-behavior-chosen-by-type/) | 2.4–2.5 | Planned |
| 05 | [Laws, Not Examples](05-laws-not-examples/) | none | Planned |
| 06 | [Effects Are Values](06-effects-are-values/) | 3.1, 4.3 | Planned |
| 07 | [One Program, Many Meanings](07-one-program-many-meanings/) | 4.1–4.3 | Planned |
| 08 | [Types as Guarantees](08-types-as-guarantees/) | none | Planned |
| | [Capstone: Crash Finder](capstone/) | none | Planned |

Each aspect has 10 exercises. In 01–03 you fill in blanks. In 04–07 you get the types and
write the rest. In 08–10 you write everything.

## How exercises work

Everything for one exercise is in one folder:

```
01-programs-as-equations/exercises/03-walk-a-list/
├── PROBLEM.md          # what to build and why
├── starter.hs          # your working file
├── test.hs             # the tests (don't edit these)
└── .solutions/
    └── solution.hs     # a reference solution
```

1. Read `PROBLEM.md`.
2. Run the test, and read what GHC says about each blank.
3. Edit `starter.hs`, and run the test again until it passes.

`starter.hs` and `test.hs` are links to files in `src/` and `test/`, because GHC needs a
module's path to match its name. Edit either one; they're the same file.

> If you cloned the repo on Windows without symlink support, `starter.hs` may be a small
> text file that contains a path. Edit the file at that path instead, or run
> `git config --global core.symlinks true` and clone again.

### Reading GHC's messages

A blank is written `_`. GHC tells you what type it must have, which names you can use, and
which values would fit. Exercise 01/01 walks through one of these messages. You can put a
`_` in your own code at any time and ask again.

Error messages can be long. Start with the file and line, then the first bullet. The rest
is detail that you'll often be able to skip.

### About solutions

Solutions are in `.solutions/`, checked into git and not hidden. Look whenever you're
stuck. The dot is a nudge, not a lock.

## What Haskell is worse at

- Memory use is hard to predict, because work that hasn't been done yet piles up.
- Algorithms that update arrays in place take more ceremony.
- A debugger helps less when evaluation order isn't the order of the source.

## Where to go next

Look at these *after* the capstone. The course leaves them out on purpose, because you
don't need them to think in Haskell.

- **Lenses** (`lens`, `optics`): reading and updating deeply nested data.
- **Free monads and effect systems** (`effectful`, `polysemy`): other answers to the
  question aspect 07 asks.
- **Template Haskell:** code that writes code when your program compiles.
- **Category theory:** where names like "functor" come from. *Category Theory for
  Programmers* (Milewski) is a good start.
- **Real applications:** `servant` for web APIs, and `persistent` or `hasql` for
  databases.

**Books:**

- *Programming in Haskell* (Hutton): short and precise. The best companion to this course.
- *Parallel and Concurrent Programming in Haskell* (Marlow): goes further than aspect 08.

**Tools:**

- [Hoogle](https://hoogle.haskell.org): search for a function by its type.
