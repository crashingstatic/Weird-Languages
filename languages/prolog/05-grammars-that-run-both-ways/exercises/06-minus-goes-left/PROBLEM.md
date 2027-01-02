# Exercise 06: Minus Goes Left

## What you're learning

8 - 3 - 2 is 3. It means (8 - 3) - 2, so an expression ends with a number, and what comes before
it is an expression again:

```prolog
expression(A - B) --> expression(A), "-", number(B).
```

You couldn't write that in 06/09 of the Haskell module, and you can't write it here. To find an
expression, it first looks for an expression. You know this from 01/07, but this time changing the
order doesn't help, since the order is part of the grammar. Turned around (a number, a minus, and an
expression), it ends, and **8 - 3 - 2 is 7.**

In Haskell, `chainLeft` read all the numbers and signs first. Then a fold put them together from the
left. Here you can do it in one pass. **What does a rule for the rest of an expression have to
know?**

## The problem

Write `expression(E)`, a grammar rule for reading. An expression has numbers and the operators
`+`, `-` and `*`, without spaces. `*` comes before the others, and everything else goes from left
to right. The meaning is the term, not its value:

```
?- phrase(expression(E), `8-3-2`), X is E.
E = 8-3-2,
X = 3.
```

Prolog's own `8-3-2` is the term `(8-3)-2`, so you can see from the printed answer whether it's
right. If it prints `8-(3-2)`, it isn't.

There must be only one way to read an expression, and it must also end when the text isn't one.

Then ask something that `chainLeft` can't answer: **which two signs between 8, 3 and 2 make 3?** A
sign that you don't know is a hole in the text: `[0'8, A, 0'3, B, 0'2]`.

## The interface

```prolog
expression(-E)      % a grammar rule
```

`number(N)` comes from 05/03.

## Hints

- An accumulator is an argument that carries what you have so far. Until now yours have been
  numbers and lists.
- Search for: DCG left recursion.

## Run the tests

From `languages/prolog/`:

```bash
./check 05/06
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 05/06`.

## After it passes

The accumulator holds a tree that grows from the leaves up. The part that's been read becomes the
left side of whatever comes next, and that's what "goes left" means.

[.solutions/old-way.pl](.solutions/old-way.pl) follows the rule from the grammar book, turned around
so that it ends. That's the most common bug in hand-written parsers. `8-3` doesn't show it, and
neither does the value of `8-3+2-2`. Look at the two terms. In 08/02, one line at the top of the
file makes the natural rule end.
