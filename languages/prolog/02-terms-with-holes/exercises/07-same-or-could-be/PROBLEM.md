# Exercise 07: Same, or Could Be?

## What you're learning

Most languages have one question about equality. With holes there are several, and they have
different answers:

| Goal | `bag(X)` and `bag(red)` |
|------|---|
| `A == B` | no |
| `A = B` | yes, **and now X is red** |
| `\+ A = B` | no |
| `dif(A, B)` | wait and see |

The bold part is the trap. `=` answers the question *by doing it*.

## The problem

An airline looks for lost bags. A description is `bag(Color, Size, Tag)`, with a hole for each
thing that the passenger doesn't remember. Write:

- `same_description(A, B)`: identical, including the unknown parts.
- `could_be(Description, Bag)`: this could be the passenger's bag.
- `ruled_out(Description, Bag)`: it can't be, whatever the passenger may remember later.
- `other_bag(Description, Bag)`: it's not this one. We know that even if the description still
  fits, because the passenger has looked at it. If they remember more later, it must never turn
  into this bag.

**Asking `could_be` must not change the description.** The passenger still doesn't remember the
color, just because you showed them a red bag.

## The interface

```prolog
same_description(?A, ?B)
could_be(?Description, ?Bag)
ruled_out(?Description, ?Bag)
other_bag(?Description, ?Bag)
```

## Hints

- `\+ Goal` never fills a hole: whatever `Goal` did is undone.

## Run the tests

From `languages/prolog/`:

```bash
./check 02/07
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 02/07`.

## After it passes

In most languages, "could be equal" and "are equal" are the same question, because nothing is ever
half known. Your crash finder in the Haskell module had to tell them apart: `possible` asked whether
conditions *could* hold.

[.solutions/old-way.pl](.solutions/old-way.pl) uses `=` as a harmless comparison. The first answer
is right. But the question left a mark on the data, and every question after it is about a
passenger who is sure that their bag was red. Aspect 04 comes back to this, and so does the
capstone, where a mix-up between "same" and "could be" would hide a real attack.
