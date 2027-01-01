# Exercise 06: Choose Well

## What you're learning

Put N queens on an N×N chessboard so that none can take another. SICP does it in 2.2.3, one column
after the other: place a queen, check it against those that are there, and go back if it doesn't
fit. That's what you'd write, too, and for 8 queens it's instant.

For 24 it isn't. The early queens take away the places of later ones, and the search only finds
out when it gets there. Then it goes back one step and does nearly the same again, many thousands
of times.

Two things can be better. When does one queen's place begin to limit the others? And **which queen
goes first?** In the Haskell capstone, you had to decide which range to split, and the wrong choice
never ended. Here it's the same.

## The problem

Write `queens(N, Queens)`. Queens is a list with N numbers: the row of the queen in column 1, then
in column 2, and so on.

Two queens can't share a row or a diagonal. On a diagonal, the distance between the rows is the
same as the distance between the columns.

`labeling(Options, Numbers)` is `label`, and the Options say what to try first. Try yours with 24
queens, with `label` and then with some options.

## The interface

```prolog
queens(+N, ?Queens)
```

## Hints

- Constraints can contain `abs(X)`.
- Search for: clpfd labeling options, first fail.

## Run the tests

From `languages/prolog/`:

```bash
./check 06/06
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 06/06`.

## After it passes

You changed no rule about queens. You changed when the program knows about them, and where it looks
first. In Haskell, your solver could split the widest range first. Here that would never end. The
queen with the fewest places left is the most likely to fail, and you want to know that soon.

[.solutions/old-way.pl](.solutions/old-way.pl) places and checks. It's also shorter, and for 8
queens nobody could tell the two apart. But "check after placing" can only ever say no. It can't
say "column 17 has one place left".
