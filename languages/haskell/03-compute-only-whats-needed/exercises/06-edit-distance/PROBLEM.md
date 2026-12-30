# Exercise 06: Edit Distance

## What you're learning

Dynamic programming usually has two parts: a rule for each cell of a table, and an order to
fill the table in, so that every cell is ready before another one reads it. The rule is the
idea. The order is bookkeeping, and it's where the bugs are.

Laziness does the bookkeeping. **You write the rule, and each cell gets computed when
something first reads it.**

## The problem

The *edit distance* between two texts is the fewest edits that turn one into the other. An
edit adds, removes or replaces one character. `kitten` to `sitting` takes 3. Spell checkers
and `diff` use this idea.

The C version looks like this:

```c
for (int i = 0; i <= m; i++) d[i][0] = i;
for (int j = 0; j <= n; j++) d[0][j] = j;
for (int i = 1; i <= m; i++)
    for (int j = 1; j <= n; j++)
        d[i][j] = a[i-1] == b[j-1] ? d[i-1][j-1]
                : 1 + min3(d[i-1][j], d[i][j-1], d[i-1][j-1]);
```

Swap the two inner loops, or run one backwards, and find out which orders still work. In
your version there will be nothing to swap.

Let cell `(i, j)` be the distance between the first `i` characters of `a` and the first `j`
of `b`. Then:

- If `j` is 0 the answer is `i`, and if `i` is 0 it's `j`.
- If character `i` of `a` equals character `j` of `b`, it's the same as cell
  `(i - 1, j - 1)`.
- Otherwise it's 1 more than the smallest of `(i - 1, j)`, `(i, j - 1)` and
  `(i - 1, j - 1)`.

## The interface

```haskell
distance :: String -> String -> Int
```

## An example to work from

This counts the shortest routes across a grid. The array's cells read the array:

```haskell
routes :: Int -> Int -> Integer
routes rows columns = table ! (rows, columns)
  where
    table = listArray ((0, 0), (rows, columns)) [cell r c | r <- [0 .. rows], c <- [0 .. columns]]
    cell 0 _ = 1
    cell _ 0 = 1
    cell r c = table ! (r - 1, c) + table ! (r, c - 1)
```

`listArray (first, last) items` makes an array, and `array ! index` reads it.
`[cell r c | r <- [0 .. rows], c <- [0 .. columns]]` is a list comprehension: `cell r c`
for each `r`, and for each `c` within it.

## Hints

- `text !! i` walks the list from the start each time. Put the characters in arrays too.
- If the long test runs out of time, look for a place where `cell` calls `cell` instead of
  reading `table`. Then the work isn't shared.
- `minimum` gives the smallest item of a list.

## Run the tests

From `languages/haskell/`:

```bash
./check 03/06
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex06EditDistance.hs`.
