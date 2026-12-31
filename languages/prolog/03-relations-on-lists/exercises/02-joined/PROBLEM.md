# Exercise 02: Joined

## What you're learning

This is the best-known predicate in Prolog, and two rules define it:

- Joining the empty list and Ys gives Ys.
- Joining `[X|Xs]` and Ys gives a list that starts with X. Its rest is Xs and Ys, joined.

In Java that would be a method that takes two lists and returns a third. Here it's **a relation
between three lists**, and any of them can be the unknown.

## The problem

Fill in both rules of `joined(Xs, Ys, Zs)`: Zs is Xs followed by Ys.

Then ask it the four questions below. In most languages that's four methods.

```prolog
joined([a, b], [c], Zs)      % join
joined(Xs, [c], [a, b, c])   % remove from the end
joined([a], Ys, [a, b, c])   % remove from the front
joined(Xs, Ys, [a, b, c])    % every way to split
```

## The interface

```prolog
joined(?Xs, ?Ys, ?Zs)
```

The library has the same predicate, called `append/3`. Write your own here. From exercise 03 on
you can use either.

## Hints

- Read the second bullet above again. It mentions four things: X, Xs, Ys, and the rest of the
  result.

## Run the tests

From `languages/prolog/`:

```bash
./check 03/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 03/02`.
