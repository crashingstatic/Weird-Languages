# Exercise 01: Try the Next

## What you're learning

`between(1, 10, X)` makes X 1. If something later in the rule fails, Prolog comes back here and
makes X 2, and so on. A place that it can come back to is called a **choice point**, and going
back to the newest one is called **backtracking**.

So a rule with three `between`s and a test is three nested loops with an `if`. You don't write the
loops, you don't write the way out of them, and **every variable that was filled in since the
choice point is a hole again**. Nothing needs to be reset.

## The problem

A Pythagorean triple is three whole numbers with A² + B² = C², such as 3, 4 and 5. Fill in a
search for all triples with A < B and C ≤ Max.

The first line is done. Let the ranges of B and C do some of the work, so that you don't need a
test for A < B.

Then ask for `triple(20, A, B, C)` in `./ask 04/01`, and press `;` through the answers. You're
going back into a rule that you thought was finished.

## The interface

```prolog
triple(+Max, ?A, ?B, ?C)
```

## Hints

- C is larger than B, and B is larger than A. `between(A, Max, B)` allows B to be the same as A.
- `X =:= Y` calculates both sides, and compares the results.

## Run the tests

From `languages/prolog/`:

```bash
./check 04/01
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 04/01`.
