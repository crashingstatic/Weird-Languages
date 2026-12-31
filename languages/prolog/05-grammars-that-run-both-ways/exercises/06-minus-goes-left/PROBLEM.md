# Exercise 06: Minus Goes Left

## What you're learning

8 - 3 - 2 is 3. It means (8 - 3) - 2, so an expression ends with a number, and what comes before
it is an expression again:

```prolog
expression(A - B) --> expression(A), "-", number(B).
```

That's true, and as a program it never ends. To find an expression, it first looks for an
expression. You know this from 01/07, but this time changing the order doesn't help, since the
order is part of the grammar.

The usual way out is to turn the rule around: a number, a minus, and an expression. **Then it
ends, and 8 - 3 - 2 is 7.**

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

## The interface

```prolog
expression(-E)      % a grammar rule
```

`number(N)` comes from 05/03.

## Hints

- Read the first number. From then on you always have an expression that's complete so far, and
  maybe it becomes part of a larger one.
- An accumulator is an argument that carries what you have so far. Until now yours have been
  numbers and lists.
- Products first: a sum consists of products, and a product consists of numbers.

## Run the tests

From `languages/prolog/`:

```bash
./check 05/06
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 05/06`.

## After it passes

The accumulator holds a tree that grows from the leaves up. The part that's been read becomes the
left side of whatever comes next, and that's what "goes left" means.

[.solutions/old-way.pl](.solutions/old-way.pl) follows the rule from the grammar book, turned
around so that it ends. That's the most common bug in hand-written parsers, and `8-3` and
`8-3+2-2` don't show it... or do they? Work out the second one. In 08/02, one line at the top of
the file makes the natural rule work as it stands.
