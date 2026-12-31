# Exercise 02: The Natural Grammar

## What you're learning

In 05/06 you wanted to write that an expression can be an expression, a minus, and a product.
That's how everybody explains it, and you weren't allowed to, because it never ends. So you wrote
a grammar with a "rest" and an accumulator. It's right, but you have to look twice to see that it
is.

A grammar rule is a predicate with two more arguments, so it can have a table as well:
`:- table expression//1.` (Two slashes, as in the module line.)

## The problem

Fill in the grammar from 05/06 as you'd explain it to somebody. `*` comes before `+` and `-`, and
everything goes from left to right.

## The interface

```prolog
expression(-E)      % a grammar rule
```

`number(N)` comes from 05/03.

## Hints

- Every rule reads like the table in a language manual. There's no accumulator, and there's
  nothing left to be clever about.

## Run the tests

From `languages/prolog/`:

```bash
./check 08/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 08/02`.
