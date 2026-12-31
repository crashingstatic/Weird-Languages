# Exercise 06: Choose Well

## What you're learning

Put N queens on an N×N chessboard so that none can take another. SICP does it in 2.2.3, one column
after the other: place a queen, check it against those that are there, and go back if it doesn't
fit. That's what you'd write, too, and for 8 queens it's instant.

For 24 it isn't. The early queens take away the places of later ones, and the search only finds
out when it gets there. Then it goes back one step and does nearly the same again, many thousands
of times.

You can improve two things. **State all constraints before you place the first queen**, so that
every choice removes places everywhere at once. And don't go from left to right. **Take the queen
that has the fewest places left**, because it's the most likely one to fail.

## The problem

Write `queens(N, Queens)`. Queens is a list with N numbers: the row of the queen in column 1, then
in column 2, and so on.

Two queens can't share a row or a diagonal. On a diagonal, the distance between the rows is the
same as the distance between the columns.

`labeling([ff], Numbers)` is `label`, but it always goes on with the number that has the fewest
values left. (`ff` is short for "first fail".) Try yours with 24 queens, with `label` and then
with `labeling([ff], ...)`.

## The interface

```prolog
queens(+N, ?Queens)
```

## Hints

- Constraints can contain `abs(X)`.
- Go through the list, and say of each queen that she's safe from all the queens after her. That
  needs the distance in an extra argument.

## Run the tests

From `languages/prolog/`:

```bash
./check 06/06
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 06/06`.

## After it passes

You changed no rule about queens. You changed when the program knows about them, and where it
looks first.

[.solutions/old-way.pl](.solutions/old-way.pl) places and checks. It's also shorter, and for 8
queens nobody could tell the two apart. But "check after placing" can only ever say no. It can't
say "column 17 has one place left".
