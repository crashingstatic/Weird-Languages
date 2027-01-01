# Exercise 04: Test Early

## What you're learning

Here's what "sorted" means: the same items, in an order where none is smaller than the one before
it. In exercise 05/04 of the Haskell module that was a law, and you used it to catch bad sorts. Here
the law sorts:

```prolog
sorted(List, Sorted) :- permutation(List, Sorted), in_order(Sorted).
```

It's also useless. 12 items have 479,001,600 orders, and this program may build all of them. But
look at how it wastes its time. If an order starts with 7, 3, it's wrong already. There are
3,628,800 orders that start like that, and the program completes every one of them before it says
no.

When could the program have known?

## The problem

The starter has two correct programs that are too slow:

- `sorted(List, Sorted)`, as above.
- `seated(Guests, Row)`: Row is an order in which every guest speaks a language that the next one
  speaks too.

Make both fast enough for 12, without a cleverer algorithm. `select(X, List, Rest)` from the library
takes one item out of a list, and tries the next one if you come back.

You don't need to know any sorting algorithm. That's lucky, because there isn't one for `seated`.

## The interface

```prolog
sorted(+List, ?Sorted)
seated(+Guests, ?Row)
```

## Hints

- The first item can be any item. What does a test of the second need to know?

## Run the tests

From `languages/prolog/`:

```bash
./check 04/04
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 04/04`.

## After it passes

Nothing about the definitions changed. The test moved into the loop that makes the choices, so a
bad start is thrown away together with everything that begins with it.

[.solutions/old-way.pl](.solutions/old-way.pl) replaces `sorted` with a real sorting algorithm,
which is the right thing to do about sorting. And then there's `seated`. It's the same exercise,
and nobody has written that algorithm for you. Aspect 06 takes this idea much further: there, a
choice is ruled out before it's even made.
