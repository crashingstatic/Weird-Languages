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

`d[i][j]` is the distance between the first `i` characters of `a` and the first `j` of `b`.

## The interface

```haskell
distance :: String -> String -> Int
```

## Arrays

```haskell
squares = listArray (0, 9) [n * n | n <- [0 .. 9]]
squares ! 3                                            -- 9
```

`listArray (first, last) items` makes an array from a list. The list here is Clojure's
`(for [n (range 10)] (* n n))`.

An index can be a pair. `listArray ((0, 0), (2, 3)) items` has 3 rows of 4, and
`[f r c | r <- [0 .. 2], c <- [0 .. 3]]` has its items in the right order.

In exercise 02, a list was made from itself.

## Hints

- `text !! i` walks the list from the start each time. Put the characters in arrays too.
- If the long test runs out of time, the same cells are computed again and again. In
  Clojure you'd have used `memoize`. What remembers its cells here?

## Run the tests

From `languages/haskell/`:

```bash
./check 03/06
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex06EditDistance.hs`.
