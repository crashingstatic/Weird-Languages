# Exercise 09: A Tree of Choices

## What you're learning

A search usually mixes two things in one loop: *what the possibilities are*, and *which to
look at next*. To change a depth-first search to breadth-first, you rewrite the loop.

With laziness, you build a tree of every possibility, even if there's no end to them. Then
you search it with a separate function. Changing the search means calling a different
function.

This tree comes back in four more aspects. In the capstone it holds every path through a
program, and a program with a loop has endless paths.

## The problem

A `Tree` is a choice between two trees, an answer or a dead end.

- `dfs tree` lists every answer, depth first. It finishes the left side of a choice before
  it looks at the right.
- `bfs tree` lists every answer, nearest to the top first. Answers on the same level come
  from left to right.
- `cutoff depth tree` keeps the first `depth` levels of choices, and puts `Dead` in place of
  every choice below them. An answer directly below the last level stays.
- `unfoldTree step start` builds a tree from a state. `step` looks at a state and says what
  is there: an `Answer`, a `Split` into two new states, or `NoAnswer`.

All four must work on an endless tree. For example, this one has an endless left side, and
an answer right next to it:

```haskell
leftward = Fork leftward (Leaf 'x')
```

`bfs` finds the answer at once. `dfs` goes left forever and never sees it. Try both in GHCi
when you're done, and keep `Ctrl+C` ready for the second one.

## The interface

```haskell
dfs        :: Tree a -> [a]
bfs        :: Tree a -> [a]
cutoff     :: Int -> Tree a -> Tree a
unfoldTree :: (s -> Step s a) -> s -> Tree a
```

`concatMap f list` applies a function that gives lists, and joins the results.

## Run the tests

From `languages/haskell/`:

```bash
./check 03/09
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A03/Ex09TreeOfChoices.hs`.
