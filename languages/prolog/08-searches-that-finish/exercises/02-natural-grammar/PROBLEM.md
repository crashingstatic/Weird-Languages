# Exercise 02: The Natural Grammar

## What you're learning

What's an expression? A number. Or an expression, a minus, and an expression. That's how everybody
explains it, and in 05/06 you couldn't write it down, because it never ends. So you wrote a grammar
with an accumulator, and you have to look twice to see that it's right.

A grammar rule is a predicate with two more arguments, so it can have a table as well:
`:- table expression//1.` (Two slashes, as in the module line.) Now the explanation ends. But it
finds two ways to read `8-3-2`, and 14 ways to read `1-1-1-1-1`. **What does it leave out?**

## The problem

Write the grammar from 05/06 again, without an accumulator, and add `^` for powers. `^` comes before
`*`, and `*` before `+` and `-`. Everything goes from left to right, except `^`: `2^3^2` is
`2^(3^2)`. There's only one way to read each expression.

## The interface

```prolog
expression(-E)      % a grammar rule
```

`number(N)` comes from 05/03.

## Hints

- Search for: associativity in a grammar.

## Run the tests

From `languages/prolog/`:

```bash
./check 08/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 08/02`.
