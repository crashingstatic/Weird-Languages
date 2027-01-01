# Exercise 01: Goals Are Terms

## What you're learning

You've met this already: `call(Goal)` in 04/08 ran a question that somebody handed over. It works
because **a question is just a term.** `member(X, [a, b])` is a piece of data with the name
`member` and two parts, until somebody calls it.

So you can put a question together, or take one apart. `=..` turns a term into a list and back:

```
?- member(X, [a, b]) =.. List.
List = [member, X, [a, b]].

?- Goal =.. [member, X, [a, b]], call(Goal).
```

## The problem

Fill in three predicates:

- `ask(Name, Args)`: put the question together, and ask it.
- `name_of(Goal, Name, N)`: Goal has the name Name, and N parts.
- `mapped(Goal, Xs, Ys)`: for each X and the Y in the same place, Goal is true. Goal is a question
  that still needs its last *two* parts, like `plus(10)`. (`plus(A, B, C)` is true if A + B is C.)

By now you've written `map` in two languages, and it always took a function. **A question has no
direction.** So what does `mapped(plus(10), L, [11, 12])` say? And what's
`mapped(plus(N), [1, 2], [4, 5])`?

## The interface

```prolog
ask(+Name, +Args)
name_of(+Goal, -Name, -N)
mapped(:Goal, ?Xs, ?Ys)
```

## Hints

- Search for: Prolog call/N.

## Run the tests

From `languages/prolog/`:

```bash
./check 07/01
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 07/01`.
