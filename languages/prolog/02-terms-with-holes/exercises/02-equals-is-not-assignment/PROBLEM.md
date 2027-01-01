# Exercise 02: Equals Is Not Assignment

## What you're learning

`X = 1 + 2` doesn't calculate anything. `1 + 2` is a term with the name `+` and two parts, and `X`
becomes that term.

To calculate, use `is`. **It works out the right side, and then makes the left side the same as
the result.**

```
?- X = 1 + 2.
X = 1+2.

?- X is 1 + 2.
X = 3.
```

`is` goes one way only. If there's a hole on the right, it raises an error, because it can't
calculate with something unknown.

## The problem

Fill in four rules, with `=` and `is`. One of them also runs backward: find out which, and why the
others don't.

Then try `N = 5, N = N + 1` in `./ask 02/02`. In C, `n = n + 1` is an ordinary line. In
Haskell, it defines a number that's never finished. Here it's a question, and the answer is no: a
variable isn't a box whose content you can replace. Once it's 5, it's 5, and 5 is not the same as
5 + 1.

## The interface

```prolog
area(+Width, +Height, -Area)          % area(3, 4, A) gives A = 12
formula(?Width, ?Height, ?Formula)    % formula(3, 4, F) gives F = 3*4
value(+Formula, -Number)              % value(3*4, N) gives N = 12
same_value(+Formula1, +Formula2)      % same_value(2*3, 5+1) is true
```

## Run the tests

From `languages/prolog/`:

```bash
./check 02/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 02/02`.
