# Exercise 09: Statements

## What you're learning

Your language gets assignment, `if`, `while` and `assert`. Those are all about change, and
you'll write them in a language that has none.

In Clojure, `run-machine` (03/10) took a state and a list of commands, and gave the final
state. This is the same idea, with two complications: a command can contain other commands,
and it can fail.

## The problem

Write `run statements store`. It gives the final store, or the first fault.

| Statement | What it does |
|-----------|--------------|
| `name := e` | gives the variable the value of `e` |
| `If c yes no` | runs `yes` if `c` holds, and `no` otherwise |
| `While c block` | runs `block` again and again, for as long as `c` holds |
| `Assert c` | does nothing if `c` holds, and stops with `AssertFailed c` if it doesn't |

A fault stops everything, wherever it happens. Reading a variable that has no value is a
fault too, as in the last exercise.

A program such as `while (0 == 0) {}` never ends, and then `run` doesn't either. That's
fine for now. Aspect 07 comes back to it.

Here is what this program looks like as data:

```
total = 0;
while (0 < n) {
  total = total + n;
  n = n - 1;
}
```

```haskell
[ "total" := Lit 0,
  While
    (Rel Lt (Lit 0) (Var "n"))
    ["total" := Arith Add (Var "total") (Var "n"), "n" := Arith Sub (Var "n") (Lit 1)]
]
```

## The interface

```haskell
run :: [Stmt] -> Store Int -> Either Fault (Store Int)
```

`:=` is a constructor. A constructor whose name starts with `:` is written between its
arguments, in patterns too: `name := e -> ...`.

## Run the tests

From `languages/haskell/`:

```bash
./check 02/09
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A02/Ex09Statements.hs`.
