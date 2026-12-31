# Exercise 03: What Was Replaced?

## What you're learning

`=..` works on every term, and not only on goals. So one small program can go through any piece of
data: an address, a formula, a program. In Java you'd need reflection for that, or a visitor for
each kind of tree.

It needs two cases. Either the term is what you're looking for, or it has a name and parts, and
you look at the parts.

## The problem

Fill in search and replace:

- `replaced(Old, New, Before, After)`: After is Before, with New in every place where Before has
  Old.

Then give it Before and After, and ask for Old and New. **You've written a tool that looks at two
versions and says what was replaced by what.**

## The interface

```prolog
replaced(?Old, ?New, +Before, ?After)
```

## Hints

- When you put a term together with `=..`, Prolog needs to know how many parts there are.
  `same_length` tells it.
- If Before is Old, only the first rule may apply.

## Run the tests

From `languages/prolog/`:

```bash
./check 07/03
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 07/03`.
