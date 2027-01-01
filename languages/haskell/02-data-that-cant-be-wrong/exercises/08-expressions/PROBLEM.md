# Exercise 08: Expressions

## What you're learning

In Clojure, a program was lists and symbols, and an evaluator had to cope with any list
that it was given. Here a program gets a type of its own. In this exercise you start the
small language that runs through the rest of the module. By the capstone, you'll have a tool
that finds the inputs that crash a program written in it.

`2 * (x - y)` is a value of type `Expr`:

```haskell
Arith Mul (Lit 2) (Arith Sub (Var "x") (Var "y"))
```

## The problem

The types are in the starter. Give them meaning:

- `arith op` is the arithmetic that `op` stands for.
- `rel op` is the comparison that `op` stands for.
- `evalExpr store e` is the value of an expression. A variable that isn't in the store is
  a fault, `Left (Unbound name)`. If several are missing, report the leftmost.
- `evalCond store c` says whether a condition holds, or passes on the fault.
- `opposite c` is a condition that is true exactly when `c` is false.

`opposite` must work for every condition, without adding a "not" to the language. The
capstone relies on it: whenever a program takes one side of an `if`, the tool also looks at
the other side.

## The interface

```haskell
arith    :: ArithOp -> Int -> Int -> Int
rel      :: RelOp -> Int -> Int -> Bool
evalExpr :: Store Int -> Expr -> Either Fault Int
evalCond :: Store Int -> Cond -> Either Fault Bool
opposite :: Cond -> Cond
```

`Store` is the one you wrote in exercise 01/10, and the starter already imports it. If
yours doesn't work yet, run `./check --use-solutions 02/08`.

An operator in parentheses is an ordinary function, so `(+) 7 3` is `10`.

## Run the tests

From `languages/haskell/`:

```bash
./check 02/08
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A02/Ex08Expressions.hs`.
