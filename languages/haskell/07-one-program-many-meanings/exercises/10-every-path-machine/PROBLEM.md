# Exercise 10: The Every-Path Machine

## What you're learning

The coverage machine tells you which branches a run took. To see what *could* happen, you'd
have to try all the inputs.

Unless a branch goes both ways. If a machine doesn't know the answer to a condition, it can
say "true" *and* "false", and go on with each. The result isn't one run but a tree of all of
them, and you already have a tree with a `>>=`.

`exec` doesn't change. It asks `branch` a question, gets an answer, and carries on. It never
finds out that this happens twice.

A loop makes the tree endless, because there's always a path that goes around once more.
That was the reason for the lazy tree in 03/09. `bfs` finds what's near the top, and
`cutoff` stops at a depth.

## The problem

Write a machine whose values are all `Unknown`, and whose branches go both ways. Then write
`paths`, the tree of every path through a program.

- Every decision is a `Fork`, with "true" on the left. That includes conditions that anyone
  could work out, such as `0 == 0`. If those didn't add a level, `while (0 == 0) { }` would
  hang the search before it could be cut off.
- Each leaf is a `Path`: the decisions on the way there, in order, and the assert that
  failed at the end, if one did. When an assert fails, that path is over.

The machine needs three abilities: choices, a record of the decisions, and a way to stop.
Think about the order. When a path stops at a failed assert, you want to keep the decisions
that led there, and the other paths should go on.

```
$ ./check --ghci 07/10
ghci> :add A06.Ex10ParsePrograms
ghci> import A03.Ex09TreeOfChoices
ghci> import A07.Ex10EveryPathMachine
ghci> Just p = parseProgram "input n; i = 0; while (i < n) { i = i + 1; } assert(i != 3);"
ghci> take 1 [path | path <- bfs (paths p), crashed path /= Nothing]
```

(`:add` loads the parser too. After it, you have to import the other modules by name.)

This gives the first crash it can *imagine*: the loop doesn't run, and the assert fails.
It can't happen, because then `i` is 0. The machine forgot the values, so it can't know. The
capstone replaces `Unknown` with the formulas from 04/10. Then every path comes with
conditions on the inputs, and you can solve them.

## The interface

```haskell
data Path = Path {decisions :: [Decision], crashed :: Maybe Cond}
data Unknown = Unknown

paths :: Program -> Tree Path
```

`lift` goes up one level, so a step from two levels down needs `lift (lift ...)`.

## Run the tests

From `languages/haskell/`:

```bash
./check 07/10
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A07/Ex10EveryPathMachine.hs`.
