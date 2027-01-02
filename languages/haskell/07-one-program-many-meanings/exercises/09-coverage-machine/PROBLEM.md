# Exercise 09: The Coverage Machine

## What you're learning

A fuzzer such as AFL wants to know which branches an input reaches. To find out, it adds
extra code to the program at every branch, with a special compiler.

You don't need any of that. `exec` asks the machine at every branch, so a machine that
writes the answers down *is* a coverage tool.

## The problem

Write a machine that runs programs normally and remembers its decisions. A `Decision` is a
condition as it was written, and which way it went. That's why `branch` gets the condition,
and not only the two values.

Then write these functions:

- `coverage program values` runs a program with these values for its inputs, in order. It
  gives every decision that was made, once, in the order of the first time. If the program
  stops with a fault, the decisions before it still count. For an assert that failed, that
  includes the assert.
- `branches statements` lists every decision that these statements could make: both ways of
  each condition, once.
- `missed program tries` lists the branches of a program that none of these inputs take.

You need a state and a way to fail, and this time the order matters. You've seen both
orders in exercise 03.

**Then use it.** The starter has a small program, `vault`. Try every tenth key:

```
$ ./check --ghci 07/09
ghci> missed vault [[key] | key <- [0, 10 .. 200]]
```

One branch is left. Find an input that takes it, and store it in `vaultKey`. Use your tool
to find it, and not a calculator.

## The interface

```haskell
type Decision = (Cond, Bool)

coverage :: Program -> [Int] -> [Decision]
branches :: [Stmt] -> [Decision]
missed   :: Program -> [[Int]] -> [Decision]
vaultKey :: Int
```

A state can hold more than one thing if you make it a record. `nub` removes repeated items
from a list.

`exec` works for many machines, and this time GHC can't always tell which one you mean. Then it
says that a type is ambiguous. Search for: type annotation in an expression.

## Run the tests

From `languages/haskell/`:

```bash
./check 07/09
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A07/Ex09CoverageMachine.hs`.
