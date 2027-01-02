# Erlang Module

This is the fourth module. It teaches you to build systems that go on when something breaks, through
Erlang. In every language you've used, the parts of a program share their memory and their fate.
Haskell answers that by proving as much as it can before the program runs. Erlang assumes that your
program has bugs that you don't know about, and asks what happens next.

A program is thousands of small processes that share nothing. When something makes no sense, one of
them dies on the spot. Another one, whose state is still clean, is told about it and decides what
to do.

**The capstone isn't built yet.** All eight aspects are ready.

**These are puzzles.** `PROBLEM.md` shows the notation that you need, and doesn't explain the idea.
Looking things up is part of it, and most exercises say what to search for. From the fourth exercise
of each aspect on, the familiar solution answers the ordinary questions and fails one of the others.
When that happens, read the question again.

## Prerequisites

- The Clojure, Haskell and Prolog modules. This one uses what you learned there, and often compares.
  Erlang's notation comes from Prolog, so you can read most of it already.
- [Docker](https://www.docker.com/products/docker-desktop/) and a text editor. You can also
  install Erlang yourself, without Docker.

You don't need any Erlang. And you don't need the other modules' containers: this one has everything.

## Setting up

The student container has Erlang in the version that the exercises were tested with. It takes about
500 MB of disk space, and works offline once it's built. Pick one of the three ways below.

### With VS Code

1. Install the
   [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
   extension.
2. Open **this folder** (`languages/erlang/`) in VS Code, not the root of the repo. The root has a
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
docker build -f .devcontainer/Dockerfile -t weird-langs:erlang .
docker run -ti --rm -v "$(pwd)":/workspaces/erlang weird-langs:erlang
```

The second command gives you a shell in the container. Run `bash .devcontainer/smoke-test.sh`
there, and then the tests. Edit the exercises on your own machine as usual, because the container
sees the same files. Leave with `exit`, and use only the second command from then on.

### Without a container

Install [Erlang/OTP](https://www.erlang.org/downloads) 29, and check that `erl` works in your
terminal. On Windows, use WSL. This way has only been tested on Linux, and only with 29.2.1.

### Your first test

Whichever way you chose, `./check 01/01` should now **fail**, because you haven't written anything
yet. If it says **`'erl' isn't installed here`**, you're in a terminal on your own machine, and not
in the container. VS Code shows the container's name at the bottom left.

## Running tests

```bash
./check 01/03                   # one exercise
./check 01                      # a whole aspect, summary only
./check --solution 01/03        # test the reference solution instead of yours
./check --use-solutions 02/10   # with the reference version of every earlier exercise
```

Every test is a question. If your answer is wrong, you see the question as you'd type it, what it
should be, and what you gave. Sometimes the right answer is a crash.

Each question stops after 5 seconds, or when it needs more than 256 MB of memory.

Exercises 08/01 to 08/03 start a few more Erlangs on your computer and connect them. They accept connections from
this computer only, and end with the test. What stays is `epmd`, a small program that knows their addresses. `epmd
-kill` ends it.

### Trying things out

`./ask` loads an exercise, and gives you Erlang's shell:

```
$ ./ask --solution 01/03
1> strip("a /* b */ c").
"a  c"
```

- End each line with a dot. If nothing happens, you probably forgot it.
- `reload().` loads your latest changes, and `q().` leaves.
- A variable keeps its value in the shell, too. `f().` forgets them all.
- `Ctrl+C` and then `a` stops something endless.

## Module structure

[SYLLABUS.md](SYLLABUS.md) describes each aspect. The short version:

| # | Aspect | SICP | Status |
|---|--------|------|--------|
| 01 | [Say What You Expect](01-say-what-you-expect/) | 1.1.6, 1.2.1, 2.2, 3.5.3 | Ready |
| 02 | [Processes That Remember](02-processes-that-remember/) | 3.1, 3.4, 3.5.2 | Ready |
| 03 | [Waiting for the Right Message](03-waiting-for-the-right-message/) | 3.4.1, 3.4.2 | Ready |
| 04 | [Let It Crash](04-let-it-crash/) | none | Ready |
| 05 | [Write the Hard Part Once](05-write-the-hard-part-once/) | 1.3, 2.4.3, 3.1.1 | Ready |
| 06 | [Programs That Repair Themselves](06-programs-that-repair-themselves/) | none | Ready |
| 07 | [Never Stop the System](07-never-stop-the-system/) | none | Ready |
| 08 | [More Than One Machine](08-more-than-one-machine/) | 3.4.2 | Ready |
| | Capstone: Carry On | none | Planned |

Each aspect has 10 exercises. In 01–03 you fill in blanks, or repair a few lines. In 04–07 you get the names and write
the rest. In 08–10 you write everything.

## How exercises work

Everything for one exercise is in one folder:

```
01-say-what-you-expect/exercises/04-nobody-planned-for-this/
├── PROBLEM.md          # what to write
├── starter.erl         # your working file
├── test.erl            # the questions (don't edit these)
└── .solutions/
    ├── solution.erl    # a reference solution
    ├── old-way.erl     # the familiar solution, which fails some of the tests
    └── after.md        # what it was about. ./check shows it when everything passes
```

1. Read `PROBLEM.md`.
2. Run the test, and read the first question that fails.
3. Edit `starter.erl`, and run the test again until it passes.
4. Read what `./check` says then, and look at `old-way.erl`.

A blank is written `?___`. Replace each one, and don't change the rest. You can fill them in one at a
time, from top to bottom: the questions that don't reach a blank already work.

### Reading Erlang's messages

- **`no function clause matching balance([{on,5}],0)`**: none of the function's clauses fits this
  call. Look at the values, and not at the code, first.
- **`no match of right hand side value {error,no_host}`**: that's what it got. The line says what
  you claimed.
- **`variable 'Entires' is unbound`**: it has no value yet. It's nearly always a misspelling.
- **`syntax error before: balance`**: the mistake is often at the end of the line *before*. Look for
  a missing comma, or for a dot that should be a semicolon.
- **`function balance/1 already defined`**: there's a dot between two clauses, where a semicolon
  belongs.
- **`"\a\b\t"`** where you expected `[7, 8, 9]`: text is a list of codes, and the shell guesses.
  It's the same list.

### About solutions

Solutions are in `.solutions/`, checked into git and not hidden. Look whenever you're stuck. The
dot is a nudge, not a lock.

## What Erlang is worse at

- Nothing checks your types before the program runs. A misspelled atom is simply another atom.
- Number crunching is slow, and so is anything that updates a large array in place.
- Messages between processes are copied. That costs time if they're large.
- Processes protect you from bugs, and not from attackers.
- There are fewer libraries, and fewer people to ask.

## Where to go next

- **Elixir**: another language for the same machine, with the same processes and supervisors, and
  more modern tools. What you learn here is what's underneath.
- *Learn You Some Erlang for Great Good!* (Hébert): free online, and the friendliest book about it.
- *Making reliable distributed systems in the presence of software errors* (Armstrong, 2003): the
  thesis behind the language, and very readable.
- [The documentation](https://www.erlang.org/doc/): start with the modules `lists` and `maps`. In
  `./ask`, `h(lists, foldl).` shows the same.
