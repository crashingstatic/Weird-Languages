# Haskell Module

This module teaches type-driven design, purity and lazy evaluation through Haskell. In C, a
function's type tells you what goes in and what comes out. In Clojure there wasn't one. In
Haskell it also tells you whether the function can touch the outside world. That one rule
changes how you design, test and debug.

One small programming language runs through the whole module. Most aspects end by adding a
piece to it, and later aspects import the piece you wrote. In the capstone, the pieces
become a tool that reads a program and works out which inputs will crash it.

## Prerequisites

- The Clojure module, with its capstone. You don't need any Haskell. The exercises build on
  what you wrote there, and name it by number: "Clojure's 02/04" is exercise 04 of its
  aspect 02.
- [Docker](https://www.docker.com/products/docker-desktop/) and a text editor. You can also
  install Haskell yourself, without Docker.

## Coming from Clojure

Recursion, `map`, `filter` and data that never changes all work as you know them. These look
familiar, and aren't:

| In Clojure | In Haskell |
|------------|------------|
| `(f x)` is a call. | `f x` is a call. Parentheses only group. |
| A call with too few arguments is an error. | It gives you a function (01/04). |
| `=` compares. | `=` defines, and `==` compares. |
| A list can hold a number and a text. | The items of a list all have the same type. |
| `reduce` | It's called `foldl'`. `foldr` is something else (01/06). |
| `nil` | There isn't one (01/09). |

## Setting up

The student container has GHC, cabal and the test libraries, in the versions that the
exercises were tested with. It takes about 6 GB of disk space, and works offline once it's
built. Pick one of the three ways below.

### With VS Code

1. Install the
   [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
   extension.
2. Open **this folder** (`languages/haskell/`) in VS Code, not the root of the repo. The
   root has a different container, for the course's authors.
3. Choose **Reopen in Container** when VS Code offers it, or run
   **Dev Containers: Reopen in Container** from the Command Palette. The first time takes a
   few minutes.
4. Open a terminal in VS Code and check that everything works:

   ```bash
   bash .devcontainer/smoke-test.sh
   ```

### With Docker and any editor

From this folder:

```bash
docker build -f .devcontainer/Dockerfile -t weird-langs:haskell .
docker run -ti --rm -v "$(pwd)":/workspaces/haskell weird-langs:haskell bash
```

The second command gives you a shell in the container. Run
`bash .devcontainer/smoke-test.sh` there, and then the tests. Edit the exercises on your own
machine as usual, because the container sees the same files. Leave with `exit`, and use only
the second command from then on.

### Without a container

On Windows, use WSL. This way has only been tested on Linux.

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

The first run downloads and builds the test libraries, which can take a few minutes. After
that, most runs take a second or two.

### Your first test

Whichever way you chose, `./check 01/01` should now **fail**, because you haven't written
anything yet. If it says something else:

- **`'cabal' isn't installed`:** you're in a terminal on your own machine, not in the
  container. VS Code shows the container's name at the bottom left.
- **The container doesn't build:** is Docker running, and is there enough disk space?

## Running tests

```bash
./check 01/03                   # one exercise
./check 01                      # a whole aspect, summary only
./check --use-solutions 01/06   # with the reference version of every earlier exercise
./check --ghci 01/03            # open GHCi with the exercise loaded
./check capstone/3              # one milestone of the capstone
```

Use `--use-solutions` when an exercise builds on an earlier one of yours that isn't
working yet. You'll need it from aspect 02 on, if at all.

Each test stops after 10 seconds, or when it has made 4 GB of data. So an endless loop
can't hang your terminal.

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
| 02 | [Data That Can't Be Wrong](02-data-that-cant-be-wrong/) | 2.1, 2.3 | Ready |
| 03 | [Compute Only What's Needed](03-compute-only-whats-needed/) | 3.5, 4.2 | Ready |
| 04 | [Behavior Chosen by Type](04-behavior-chosen-by-type/) | 2.4–2.5 | Ready |
| 05 | [Laws, Not Examples](05-laws-not-examples/) | none | Ready |
| 06 | [Effects Are Values](06-effects-are-values/) | 3.1, 4.3 | Ready |
| 07 | [One Program, Many Meanings](07-one-program-many-meanings/) | 4.1–4.3 | Ready |
| 08 | [Types as Guarantees](08-types-as-guarantees/) | none | Ready |
| | [Capstone: Crash Finder](capstone/) | none | Ready |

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

The next module is Prolog. Both languages are declarative: in Haskell you say what a value is,
and in Prolog you say what's true. Some of your exercises from here come back there, and can
then be asked backward.

If you'd like to stay with Haskell for a while, look at these *after* the capstone. The course
leaves them out on purpose, because you don't need them to think in Haskell.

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
