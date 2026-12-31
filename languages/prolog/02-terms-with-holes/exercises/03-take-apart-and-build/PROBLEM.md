# Exercise 03: Take Apart and Build

## What you're learning

You can put a term right in the head of a rule. If the caller has a line, this takes it apart:

```prolog
start(line(Start, _), Start).
```

`_` is a hole that you don't care about. There are no getters, and there's no constructor either.
**The same clause builds a line when the caller doesn't have one yet**, with a hole for every part
that nobody has mentioned.

## The problem

A line is `line(point(X1, Y1), point(X2, Y2))`. Fill in three facts:

- `ends(Line, Start, End)`: the line runs from Start to End.
- `vertical(Line)`: the line is vertical, which means that both points have the same X.
- `reversed(Line1, Line2)`: the same line, drawn from the other end.

None of them needs a `:-`, or an `=`.

Then ask `vertical(line(point(2, 3), End))`. You wrote a test for vertical lines, and it draws
one. It's drawn as far as anybody knows: the height is still open.

## The interface

```prolog
ends(?Line, ?Start, ?End)
vertical(?Line)
reversed(?Line1, ?Line2)
```

## Hints

- "The same" is said by using the same name twice, as in aspect 01.

## Run the tests

From `languages/prolog/`:

```bash
./check 02/03
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 02/03`.
