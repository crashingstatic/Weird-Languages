# Exercise 03: Either Way

## What you're learning

A predicate can have several rules. Prolog tries **every one of them**, from top to bottom, and
collects the answers. This isn't `if`/`else`, and it isn't like Haskell, where only the first
equation that fits counts. When the first rule gives an answer, the others still get their turn.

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

- If the test says "Still running" or "Ran out of memory": which question does your new rule ask
  first?
- `;` separates conditions, just as `,` does.

## Run the tests

From `languages/prolog/`:

```bash
./check 01/03
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/03`.
