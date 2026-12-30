# Exercise 10: Parallel Search

## What you're learning

In 03/09 you separated a tree of choices from the way you search it. Because of that, you
can now search it with several workers, and nothing that *builds* a tree has to know.

Pure code makes this easier than elsewhere. Two workers can look at any two parts of the
tree, because nothing in it ever changes. There are only two things to take care of:

- **Order.** Workers finish in a different order every time. A tool that lists its findings
  in a new order on each run is a pain to test and to use.
- **Laziness.** A worker that finds `Leaf (slow 7)` hasn't computed anything yet. If it hands
  that over as it is, the work is done later, by whoever looks at the result. Then eight
  workers do nothing, and one thread does it all.

## The problem

Write `dfsWith`. It gives **the same list as `dfs`, in the same order**, but the work is done
by a number of workers. Use the `pool` from exercise 09.

- One worker and eight workers give the same list, every time.
- The answers are worked out by the workers. `evaluate x` is an I/O step that works out `x`
  right there, and gives it back.

The tree has to end somewhere. For an endless one, use `cutoff` first.

How can you put the answers in order at the end, if you don't know when each one was found?
Each job can carry more than a tree.

## The interface

```haskell
dfsWith :: Int -> Tree a -> IO [a]
```

`sortOn f list` sorts a list by `f` of each item. Lists can be compared too, item by item,
and `False` is less than `True`.

## Try it yourself

By default, GHC runs all threads on one core. `setNumCapabilities` gives it more, and
`:set +s` shows the time that each line takes:

```
$ ./check --ghci 08/10
ghci> import Control.Concurrent
ghci> slow n = length (filter even [1 .. 3000000 + n])
ghci> tree = foldr (Fork . Leaf . slow) Dead [1 .. 8]
ghci> setNumCapabilities 4
ghci> :set +s
ghci> dfsWith 1 tree
ghci> tree = foldr (Fork . Leaf . slow) Dead [1 .. 8]
ghci> dfsWith 4 tree
```

Why does the tree have to be made again before the second search?

## Run the tests

From `languages/haskell/`:

```bash
./check 08/10
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A08/Ex10ParallelSearch.hs`.
