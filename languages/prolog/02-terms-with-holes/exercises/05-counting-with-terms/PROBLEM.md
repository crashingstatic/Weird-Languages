# Exercise 05: Counting with Terms

## What you're learning

Here's a way to write numbers that needs no arithmetic. Zero is `z`. The number after N is `s(N)`,
for "successor". So 3 is `s(s(s(z)))`.

It's a terrible way to store numbers, and a good way to see something. `is` can't calculate with
holes, but a term can *contain* one: `s(s(N))` means **"at least 2"**. A relation about these
numbers can use what it knows, and leave the rest open.

## The problem

Write three predicates:

- `added(A, B, C)`: A + B = C.
- `doubled(A, B)`: B is twice A.
- `less(A, B)`: A is smaller than B.

You need two rules for `added`. Adding nothing to B gives B. And if A + B = C, then what do you
know about the number after A?

Use `added` to write the other two. Then ask `added(A, B, s(s(s(z))))` for every way to split 3.

## The interface

```prolog
added(?A, ?B, ?C)
doubled(?A, ?B)
less(?A, ?B)
```

When C is known, every question about `added` must end.

## Hints

- For the second rule, take one `s` off the front of A *and* off the front of C.
- A is smaller than B if you can add something to A and get B, and that something isn't zero.

## Run the tests

From `languages/prolog/`:

```bash
./check 02/05
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 02/05`.

## After it passes

Subtraction, comparing, halving, and "all the ways to split 3" came out of two lines about adding.

[.solutions/old-way.pl](.solutions/old-way.pl) adds the way a loop does: move one from A to B until
A is empty. It gives the right sums, and it even subtracts. But C stays the same at every step, so
nothing tells the search that A is already too big. Your version takes something off C each time.
When C runs out, so does the search.
