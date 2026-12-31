# Exercise 05: Sudoku

## What you're learning

A Sudoku solver in C or Java looks like this: find an empty cell, try 1 to 9, check the row, the
column and the block, go on, and undo if it fails. A good one also keeps track of what each cell
can still be, and that's a few hundred lines.

The rules of the game have three sentences. **How long should the program be?**

## The problem

Write `sudoku(Rows)`. Rows is a list of nine rows, and each is a list of nine digits or holes. In
every row, every column and every 3×3 block, each digit from 1 to 9 appears once.

Useful parts:

- `all_distinct(List)` says that all items are different. It takes longer than `all_different`,
  and it finds out more: if two cells can only be 1 or 2, it knows that no other cell can be.
- `transpose(Rows, Columns)` from `clpfd` turns a table on its side.
- `maplist(all_distinct, Rows)` says it about each of the Rows. `maplist(P, Xs)` is true if `P` is
  true for each X.

Then ask whether a puzzle has a *second* solution. A solver in C stops at the first one. If you
make puzzles and not only solve them, this is the question that matters.

## The interface

```prolog
sudoku(?Rows)
```

## Hints

- State all the rules first. Try values at the end.
- `append(Rows, Cells)` with two arguments joins a list of lists into one.
- For the blocks, take three rows, and then three items from each of them at a time.

## Run the tests

From `languages/prolog/`:

```bash
./check 06/05
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 06/05`.

## After it passes

Three rules, one line each, and the last line says "try what's left". For an easy puzzle nothing
is left.

[.solutions/old-way.pl](.solutions/old-way.pl) tries one cell after the other, and checks what it
did. For most puzzles in a newspaper that's good enough, and you wouldn't notice a difference. It
finds out *after* each choice that it was wrong. Yours never makes most of those choices.
