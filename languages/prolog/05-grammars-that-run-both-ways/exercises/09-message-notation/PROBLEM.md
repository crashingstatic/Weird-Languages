# Exercise 09: Message Notation

## What you're learning

The capstone uses this exercise as it is. Papers about security protocols write messages like this:

```
{Na, A}pk(B)
```

That's `enc(pair('Na', 'A'), pk('B'))` in the terms from 02/09. A box in a box is common, and so
is a box that's handed on to someone else:

```
{Kab, {Kab, A}k(B,S)}k(A,S)
```

You'll read files with these messages, and you'll print the attacks you find. **So you need both
directions, and they must agree.** In the Haskell module, you said twice when an expression needs
parentheses: in `render`, and again in the parser.

An atom that begins with a capital letter needs quotes: `'Na'` is an atom, and `Na` would be a
hole.

## The problem

Write a grammar rule `message(M)`, for these terms:

| Text | Term |
|------|------|
| `Na`, `A`, `Kab` | the atoms `'Na'`, `'A'`, `'Kab'` |
| `X, Y` | `pair(X, Y)`. Three things are `pair(X, pair(Y, Z))`. |
| `(X, Y), Z` | `pair(pair(X, Y), Z)` |
| `{X}Key` | `enc(X, Key)` |

A Key is one of these:

| Text | Term |
|------|------|
| `pk(B)` | `pk('B')`, the public key of B |
| `k(A,S)` | `k('A', 'S')`, a secret key that A and S share |
| `Kab` | the atom `'Kab'` |
| `(Na, Nb)` | `pair('Na', 'Nb')`, a key that's put together |

There's exactly one space after a comma, except in `k(A,S)`, where there's none.

Each term has one text, and each text has one term. There must be exactly one answer in each
direction, and then the search must end.

`name(Name)` in the starter is a grammar rule for one name. It isn't pretty. `atom_codes` needs to
know one side, so there has to be a rule for each direction. `var(X)` succeeds while X is a hole,
and `nonvar(X)` when it isn't.

## The interface

```prolog
message(?M)         % grammar rules. M or the text must be known.
name(?Name)
```

## Hints

- Which part of `X, Y` can be a pair without parentheses, and which can't?
- In a grammar, a parenthesis in the text is `"("`.

## Run the tests

From `languages/prolog/`:

```bash
./check 05/09
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 05/09`.

## After it passes

The box in a box needed no thought at all. A message contains a key and a message, so its rule
mentions a key and a message.

[.solutions/old-way.pl](.solutions/old-way.pl) splits the text at the commas, and takes the parts
apart. `{Na, A}pk(B)` is fine. As soon as there's a comma inside a box inside a box, splitting
cuts it in half. You could count braces. Then you could count parentheses. Each fix is a small
piece of a grammar, written down in a place where nobody can see it.
