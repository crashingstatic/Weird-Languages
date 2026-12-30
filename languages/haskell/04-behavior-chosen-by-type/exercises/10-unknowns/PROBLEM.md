# Exercise 10: Unknowns

## What you're learning

Your evaluator runs on numbers and on ranges. Now for the step that makes the capstone
possible: running a program when you **don't know its inputs**.

If you don't know `a`, then `a + 1` is still something. It's the formula `a + 1`. So let the
values *be* formulas. You already have a type for those: `Expr`.

Running a program on formulas is called **symbolic execution**. Tools such as KLEE and angr
are built on it, and use it to find inputs that crash real software. In your evaluator, it's
one more instance.

## The problem

1. Write `instance Domain Expr`. Combining two formulas makes a larger formula. Use
   `simplify` from exercise 02/10 to keep it small.
2. Write `unknowns names`, a store in which each name stands for itself: reading `"a"` gives
   the formula `Var "a"`.
3. Write `assignAll assignments store`. It runs a list of assignments in order, in any
   `Domain`, and gives the final store or the first fault.

Then look at what you have. The same two assignments,

```
x = a + 1;
y = x * 2;
```

give `y = 22` if `a` is 10, `y` from 2 to 20 if `a` is from 0 to 9, and `y = (a + 1) * 2` if
you don't know `a` at all. `assignAll` doesn't know which one it's doing.

There's no `if` or `while` here, because a formula doesn't tell you which way to go. That
needs aspect 07.

## The interface

```haskell
-- an instance of Domain for Expr

unknowns  :: [Name] -> Store Expr
assignAll :: Domain v => [(Name, Expr)] -> Store v -> Either Fault (Store v)
```

## Run the tests

From `languages/haskell/`:

```bash
./check 04/10
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A04/Ex10Unknowns.hs`.
