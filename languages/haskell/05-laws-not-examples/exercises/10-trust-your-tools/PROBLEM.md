# Exercise 10: Trust Your Tools

## What you're learning

A bug finder with a bug is worse than none, because people believe it. If `opposite` gets one
case wrong, the capstone quietly skips the paths where the crash is.

You've written three tools that everything else will rely on. Each came with a handful of
example tests. Now write down what each one promises, so the promise can be checked against
thousands of inputs.

## The problem

Write three laws. Each takes the function to test, and makes its own random input.

**`simplifyLaw`**: the simplified expression means the same as the original, whatever the
variables hold. It's also never larger. (A "simplifier" that adds `+ 0` everywhere keeps the
meaning.)

**`oppositeLaw`**: whenever the condition is true, its opposite is false, and the other way
round.

**`intervalLaw`**: the result holds every number that you can get by picking one from each
side, and it's the smallest interval that does. (If "every number" were enough, "from minus a
million to a million" would nearly always be right.)

The tests run your laws on your own functions from 02/08, 02/10 and 04/09, and on fourteen
broken ones.

Two things to think about:

- `a < b` and `b < a` are opposites except when the two are equal. How often are two random
  numbers equal? For the values of variables, it's better not to be random at all: try
  *every* pair of small numbers, for each random condition.
- For small intervals, you can find the right answer by brute force, and compare.

If a law fails on your own function, look at the counterexample. You may have found a real
bug.

## The interface

```haskell
simplifyLaw :: (Expr -> Expr) -> Property
oppositeLaw :: (Cond -> Cond) -> Property
intervalLaw :: (ArithOp -> Interval -> Interval -> Interval) -> Property
```

`forAll recipe law` makes a `Property`. So does `forAllShrink recipe shrinkExpr law`, which
also shrinks what it finds. Use your recipes from exercise 09.

## Run the tests

From `languages/haskell/`:

```bash
./check 05/10
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A05/Ex10TrustYourTools.hs`.
