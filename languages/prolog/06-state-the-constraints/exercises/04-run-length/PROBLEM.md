# Exercise 04: Run Length

## What you're learning

`a a b c c c` can be written as "2 a, 1 b, 3 c". That's called run-length encoding, and fax
machines used it. It needs an encoder and a decoder.

If you did the Haskell module, you wrote both in exercise 01/08, and then you knew that they fit
because of a law:

```haskell
decode (encode xs) == xs
```

In 03/08 you wrote one relation for a list and its groups. It couldn't count, since counting had a
direction. **Now it doesn't.**

## The problem

Write `encoded(List, Runs)`. Runs is a list of `X*N`: the item X, N times.

```
?- encoded([a, a, b], Runs).
Runs = [a*2, b*1].

?- encoded(List, [a*2, b*1]).
List = [a, a, b].
```

There must be exactly one answer in each direction, and then the search must end. Two neighbors in
Runs never have the same item, and there's no `a*0`.

**A question to think about:** is `encode (decode runs) == runs` a law too? What does your
relation say about `[a*1, a*1]`, and what does the Haskell version say?

## The interface

```prolog
encoded(?List, ?Runs)       % one of them must be known
```

## Hints

- This has the same shape as your solution to 03/08, with a number where the group was.
- For the search to end, the number of items that are still to come has to reach 0, and must not
  go below.

## Run the tests

From `languages/prolog/`:

```bash
./check 06/04
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 06/04`.

## After it passes

Neither direction is the real one. The number in `X*N` limits the search when you decode, the list
limits it when you encode, and the same line says both.

[.solutions/old-way.pl](.solutions/old-way.pl) is an encoder: it counts while it walks along the
list. To decode, it would need a list to walk along. You'd write the decoder next, and then a test
that the two agree.
