# Exercise 03: The Check Digit

## What you're learning

The last digit of a card number is there to catch typing mistakes. Every web shop has a function
that checks it. Someone else has a function that works out the last digit for a new card. If a
digit on your card is worn off, you need a third function, and nobody has written it.

It's one fact about 16 digits. **State it, and the digit that you leave open is the one that you
get.**

## The problem

This is the rule. Start from the right. Every second digit counts double. If doubling gives a
number with two digits, add them up (so 7 counts as 14, and then as 1 + 4 = 5). The number is
valid if the total ends with 0.

Fill in the blanks. `//` divides and drops the rest, and `mod` gives the rest.

Then write down a question that no web shop asks: **what does this check *miss*?** The most common
typing mistake is to swap two digits that are next to each other.

- `unnoticed(A, B)`: A and B are digits, and A is the smaller one. There's a valid number in which
  they're next to each other, and it's still valid if you swap them. Give every such pair.

## The interface

```prolog
valid(?Digits)      % a list of digits. Its length must be known.
unnoticed(?A, ?B)
```

`valid` leaves digits open if there are several possibilities. Use `label` to try them.

## Run the tests

From `languages/prolog/`:

```bash
./check 06/03
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 06/03`.
