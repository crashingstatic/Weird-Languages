# Exercise 03: Either Way

## What you're learning

A predicate can have several rules. Prolog tries **every one of them**, from top to bottom, and
collects the answers. This isn't `if`/`else`. When the first rule gives an answer, the others
still get their turn.

So "or" is usually just another rule:

```prolog
parent(P, C) :- mother(P, C).
parent(P, C) :- father(P, C).
```

Inside a rule you can also write "or" as `;`.

## The problem

The starter lists some borders, but each border only once: `border(portugal, spain)`, and not the
other way around.

- `next_to(X, Y)` should hold in both directions. One rule is there. Add the other.
- `connected(X, Y)`: you can drive from X to Y, or take a ferry, in either direction. Finish the
  rule.

## The interface

```prolog
next_to(X, Y)     % X and Y share a border
connected(X, Y)   % they share a border, or there's a ferry
```

## Hints

- Use `border` in your new rule, and not `next_to`. `next_to(X, Y) :- next_to(Y, X).` is a true
  statement, but it answers a question by asking the same question, forever.
- `;` separates conditions, just as `,` does. You can use it more than once.

## Run the tests

From `languages/prolog/`:

```bash
./check 01/03
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/03`.
