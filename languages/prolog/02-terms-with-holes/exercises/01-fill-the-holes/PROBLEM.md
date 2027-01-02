# Exercise 01: Fill the Holes

## What you're learning

You've met data with parts: `stop(madrid, direct)` in 01/06, and `booking(bob, lab, monday)` in
01/09. Each is a **compound term**: a name, and its parts. Nothing gets computed.

You know two kinds of `=`. C's changes a variable, and Haskell's defines a name. Prolog's does
neither. It takes two terms and **makes them the same, by filling in holes on either side**. That's
called *unifying* them. If no way of filling the holes makes them the same, it fails.

```
?- point(X, 4) = point(3, Y).
X = 3,
Y = 4.
```

In your Clojure engine, `match` had a pattern on one side and a fact on the other. So does an
equation in Haskell. Here neither side is the pattern.

## The problem

The starter has six questions. Work out on paper what the hole `X` becomes, and write that down as
the second argument of `answer/2`. If the two sides can't be made the same, write `no`.

Then check yourself: ask Prolog the same questions in `./ask 02/01`.

## The interface

```prolog
answer(Number, X)   % what X becomes, or no
```

## Hints

- Two terms can only be made the same if they have the same name and the same number of parts.
  Then go through the parts from left to right.
- Once a hole is filled, it's filled everywhere. That's what makes 3, 4, 5 and 6 interesting.

## Run the tests

From `languages/prolog/`:

```bash
./check 02/01
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 02/01`.
