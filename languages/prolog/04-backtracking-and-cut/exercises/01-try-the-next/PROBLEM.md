# Exercise 01: Try the Next

## What you're learning

`between(1, 10, X)` makes X 1. If something later in the rule fails, Prolog comes back here and
makes X 2, and so on. A place that it can come back to is called a **choice point**, and going
back to the newest one is called **backtracking**.

So three `between`s and a test are a search, and **every variable that was filled in since the
choice point is a hole again**. Nothing needs to be reset.

In exercise 06/07 of the Haskell module you wrote this:

```haskell
do a <- from 1
   b <- from a
   c <- from b
   guard (a * a + b * b == c * c)
   pure (a, b, c)
```

With a list it never found anything, because it tried every `c` for the first `a` and `b`. So you
built a tree, and searched it with `bfs`. Prolog has no tree and no `bfs`. It always tries the
newest choice first.

## The problem

Write it anyway: `triple(A, B, C)` gives every triple of whole numbers with A² + B² = C² and
A < B, sooner or later. There's no upper limit. `between(1, inf, X)` never runs out of numbers.

If C is known, the search must end.

Then ask for `triple(A, B, C)` in `./ask 04/01`, and press `;` through the answers. You're going
back into a rule that you thought was finished.

## The interface

```prolog
triple(?A, ?B, ?C)
```

## Hints

- `X =:= Y` calculates both sides, and compares the results.

## Run the tests

From `languages/prolog/`:

```bash
./check 04/01
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 04/01`.
