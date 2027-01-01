# Prolog Module

This module teaches relational programming through Prolog. Clojure and Haskell run functions:
arguments go in, and a result comes out. Prolog has none. You state what's true, and then you ask
questions. The same few lines answer "is this right?", "what would make it right?" and "what are all
the ways?", because nothing in them says which part is the input.

You've built something like it: the Datalog engine in Clojure's capstone. Now it's the other way
around. The engine is built in, and you write the rules. Yours always finished, gave each answer
once, and could only repeat values that were in the facts. Prolog does none of that, and that's its
power and its price.

**The way you usually work won't get you through.** From the fourth exercise of each aspect on, the
tests ask questions that the familiar solution can't answer. When that happens, read the question
again. It's telling you what to think about differently.

Many exercises are about security, since that's where "what else would this accept?" matters
most. You don't need a background in it.

## Prerequisites

- The Clojure and Haskell modules, with their capstones. The exercises refer to both by number:
  "Haskell's 06/06" is exercise 06 of its aspect 06. A number alone, such as 02/09, is an exercise
  of this module.
- [Docker](https://www.docker.com/products/docker-desktop/) and a text editor. You can also
  install SWI-Prolog yourself, without Docker.

You don't need any Prolog. Haskell declares what values *are*, and Prolog declares what relations
*hold*. Six exercises put the two side by side.

## Setting up

The student container has SWI-Prolog in the version that the exercises were tested with. It takes
about 500 MB of disk space, and works offline once it's built. Pick one of the three ways below.

### With VS Code

1. Install the
   [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
   extension.
2. Open **this folder** (`languages/prolog/`) in VS Code, not the root of the repo. The root has a
   different container, for the course's authors.
3. Choose **Reopen in Container** when VS Code offers it, or run
   **Dev Containers: Reopen in Container** from the Command Palette.
4. Open a terminal in VS Code and check that everything works:

   ```bash
   bash .devcontainer/smoke-test.sh
   ```

### With Docker and any editor

From this folder:

```bash
docker build -f .devcontainer/Dockerfile -t weird-langs:prolog .
docker run -ti --rm -v "$(pwd)":/workspaces/prolog weird-langs:prolog
```

The second command gives you a shell in the container. Run `bash .devcontainer/smoke-test.sh`
there, and then the tests. Edit the exercises on your own machine as usual, because the container
sees the same files. Leave with `exit`, and use only the second command from then on.

### Without a container

Install [SWI-Prolog](https://www.swi-prolog.org/Download.html) 11.0.4, and check that `swipl` works
in your terminal. On Windows, use WSL. This way has only been tested on Linux, and only with this
version.

### Your first test

Whichever way you chose, `./check 01/01` should now **fail**, because you haven't written anything
yet. If it says **`'swipl' isn't installed here`**, you're in a terminal on your own machine, and
not in the container. VS Code shows the container's name at the bottom left.

## Running tests

```bash
./check 01/03                   # one exercise
./check 01                      # a whole aspect, summary only
./check --use-solutions 02/10   # with the reference version of every earlier exercise
./check --solution 01/03        # test the reference solution instead of yours
./check capstone/3              # one milestone of the capstone
```

Every test is a question. If your answer is wrong, you see the question as you'd type it, what the
right answers are, and what you gave.

Use `--use-solutions` when an exercise builds on an earlier one of yours that isn't working yet.

Each question stops after 5 seconds (10 in the capstone). "Still running" and "Ran out of memory"
usually mean that your rules go around in circles. That's normal here, and learning to see why is
part of the course.

### Asking your own questions

This is how you work in Prolog. Load an exercise, and ask:

```
$ ./ask --solution 01/03
?- next_to(france, X).
X = italy ;
X = spain.
```

- End each question with a dot. If nothing happens, you probably forgot it.
- Press `;` for the next answer, and Enter to stop.
- `make.` loads your latest changes, and `halt.` leaves.
- `Ctrl+C` and then `a` stops something endless.

## Module structure

[SYLLABUS.md](SYLLABUS.md) describes each aspect. The short version:

| # | Aspect | SICP | Status |
|---|--------|------|--------|
| 01 | [Facts, Rules and Queries](01-facts-rules-and-queries/) | 4.4.1 | Ready |
| 02 | [Terms with Holes](02-terms-with-holes/) | 4.4.2, 4.4.4 | Ready |
| 03 | [Relations on Lists](03-relations-on-lists/) | 2.2, 3.3.2 | Ready |
| 04 | [Backtracking and Cut](04-backtracking-and-cut/) | 4.3 | Ready |
| 05 | [Grammars That Run Both Ways](05-grammars-that-run-both-ways/) | 4.3.2 | Ready |
| 06 | [State the Constraints](06-state-the-constraints/) | 3.3.5 | Ready |
| 07 | [Programs as Data](07-programs-as-data/) | 4.1, 4.4.4 | Ready |
| 08 | [Searches That Finish](08-searches-that-finish/) | 4.4.3 | Ready |
| | [Capstone: Protocol Breaker](capstone/) | none | Ready |

Each aspect has 10 exercises. In 01–03 you fill in blanks. In 04–07 you get the names and write
the rest. In 08–10 you write everything.

## How exercises work

Everything for one exercise is in one folder:

```
01-facts-rules-and-queries/exercises/04-who-can-read/
├── PROBLEM.md          # what to write and why
├── starter.pl          # your working file
├── test.pl             # the questions (don't edit these)
└── .solutions/
    ├── solution.pl     # a reference solution
    └── old-way.pl      # the familiar solution, which fails some of the tests
```

A few exercises also have a `programs.pl`, with rules that yours work on.

1. Read `PROBLEM.md`, up to "After it passes".
2. Run the test, and read the first question that fails.
3. Edit `starter.pl`, and run the test again until it passes.
4. Read "After it passes", and look at `old-way.pl`.

A blank is written `___`, with three underscores. Replace each one, and don't change the rest.

### Reading Prolog's messages

- **`Not written yet: next_to/2`**: the starter's first line promises a predicate called `next_to`
  with two arguments, and there's no rule for it. `message//1`, with two slashes, is a grammar
  rule.
- **`only used once: Freind. Is it misspelled?`**: you mentioned a variable, and then never again.
  It's nearly always a misspelling. If you meant it, call it `_Friend`.
- **`Syntax error: Operator expected`**: the mistake is often at the end of the line *before*. Look
  for a missing dot or comma.
- **`false.`**: that's not an error. It's an answer. A misspelled name of a person also gives
  `false`.

### About solutions

Solutions are in `.solutions/`, checked into git and not hidden. Look whenever you're stuck. The
dot is a nudge, not a lock.

## What Prolog is worse at

- Nothing checks your names and types. A misspelled atom is simply another atom.
- You have to know the order in which it searches, although the rules don't mention it.
- Heavy arithmetic, and anything that updates an array in place, is slow.
- The debugger shows you a search, and that takes some getting used to.
- There are fewer libraries, and fewer people to ask.

## Where to go next

The next module is Erlang. Patterns and `=` look familiar there, and some of the notation comes
straight from Prolog. But `=` only matches in one direction again, and nothing gets searched. What's
new is a program made of many small ones that share nothing, and that are allowed to crash.

If you'd like to stay with Prolog for a while, look at these *after* the capstone. The course leaves
them out on purpose, because you don't need them to think in Prolog.

- **Datalog** (`Soufflé`, `CodeQL`): what you built in Clojure's capstone, made for code with
  millions of lines. It has Prolog's rules, without the endless searches. After 08/06 you know how it
  works.
- **Answer set programming** (`clingo`): state the rules, and get every world that fits them.
- **miniKanren** (*The Reasoned Schemer*): the relations without the cut, in a few lines of Scheme.
- **Mercury**: Prolog with types, and with directions that the compiler checks.
- **Higher-order programming**: `foldl`, and lambdas with `library(yall)`.

**Books:**

- [*The Power of Prolog*](https://www.metalevel.at/prolog) (Triska): free, modern, and in the same
  spirit as this course.
- *The Art of Prolog* (Sterling and Shapiro): the classic.

**Tools:**

- [SWISH](https://swish.swi-prolog.org): Prolog in the browser.
- [The SWI-Prolog manual](https://www.swi-prolog.org/pldoc/doc_for?object=manual): in `./ask`, you
  can also type `help(append/3).`
