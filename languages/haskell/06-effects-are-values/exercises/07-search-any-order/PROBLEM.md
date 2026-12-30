# Exercise 07: Search in Any Order

## What you're learning

Here's a search for Pythagorean triples, written like the last exercise:

```haskell
do a <- [1 ..]
   b <- [a ..]
   c <- [b ..]
   guard (a * a + b * b == c * c)
   pure (a, b, c)
```

It's correct, and it never finds anything. It starts with `a = 1` and `b = 1`, and tries
every `c` forever. The usual fix is to rearrange the loops around an upper limit, and then
the code no longer looks like the question.

The question is fine. A list is the wrong thing to answer it with, because a list has one
order, and in this case the order is useless.

Your tree of choices from 03/09 has no order. It holds the possibilities, and `bfs` or `dfs`
decides where to look first. If the tree has a `>>=`, the same `do` block builds a tree.

## The problem

1. Write `pure` and `>>=` for `Tree`. Every answer is replaced by the tree of what follows
   from it. The rest keeps its shape.
2. Write `empty` and `<|>`, from the class `Alternative`. `guard` uses `empty` to give up.
3. Write `from n`, an endless tree with every number from `n` up.
4. Write `triples`. Then ask for as many as you like:

   ```
   $ ./check --ghci 06/07
   ghci> import A03.Ex09TreeOfChoices
   ghci> take 5 (bfs triples)
   ```

Try `dfs` too, and be ready to press `Ctrl+C`.

In the capstone, the tree holds every path through a program. A loop can make one of them
endless, and the crash is on the other one.

## The interface

```haskell
-- instances of Applicative, Monad and Alternative for Tree

from    :: Int -> Tree Int
triples :: Tree (Int, Int, Int)
```

## Hints

- `>>=` has one equation for each constructor. Compare them with your `fmap` from 04/06.
- `from n` is a choice between the answer `n` and all the numbers after it.

## Run the tests

From `languages/haskell/`:

```bash
./check 06/07
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A06/Ex07SearchAnyOrder.hs`.
