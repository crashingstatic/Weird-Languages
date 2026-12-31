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

`call` can also add parts at the end. `call(<(3), X)` asks `3 < X`.

## The problem

Fill in three predicates:

- `ask(Name, Args)`: put the question together, and ask it.
- `name_of(Goal, Name, N)`: Goal has the name Name, and N parts.
- `kept(Test, List, Kept)`: Kept has the items of List for which Test is true. Test is a question
  that still needs its last part, like `<(3)`.

## The interface

```prolog
ask(+Name, +Args)
name_of(+Goal, -Name, -N)
kept(:Test, +List, -Kept)
```

## Hints

- A pair of rules for `kept`: one for an item that passes the test, and one with `\+` for an item
  that doesn't.

## Run the tests

From `languages/prolog/`:

```bash
./check 07/01
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 07/01`.
