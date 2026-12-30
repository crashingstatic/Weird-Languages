# Exercise 07: A Search Tree

## What you're learning

A type can refer to itself. That's all a tree needs: no null pointers and no node class.

```haskell
data SearchTree a = Empty | Node (SearchTree a) a (SearchTree a)
```

Functions over a recursive type nearly write themselves. There's one equation for each
constructor, and a recursive call wherever the type refers to itself.

## The problem

Write four functions for a binary search tree without duplicates:

- `insert value tree` adds a value in the right place. If it's already there, the tree
  stays the same.
- `member value tree` says whether the value is in the tree. Follow one path down, and
  don't search both sides.
- `toSortedList tree` gives every value in order.
- `fromList list` builds a tree from a list.

You don't need to balance the tree.

`insert` doesn't change its argument. It builds new nodes along one path and shares every
other branch with the old tree, so it isn't as wasteful as it sounds.

## The interface

```haskell
insert       :: Ord a => a -> SearchTree a -> SearchTree a
member       :: Ord a => a -> SearchTree a -> Bool
toSortedList :: SearchTree a -> [a]
fromList     :: Ord a => [a] -> SearchTree a
```

`Ord a =>` means that `a` can be compared with `<` and `>`. `toSortedList` doesn't need
it, because the tree is already in order.

This type can still hold a badly ordered tree: `Node (Node Empty 9 Empty) 1 Empty`
compiles. In aspect 05 you'll write a generator that only makes good ones.

## Hints

- `insert new tree@(Node left x right)` names the whole tree *and* its parts.
- `fromList` is a fold.

## Run the tests

From `languages/haskell/`:

```bash
./check 02/07
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A02/Ex07SearchTree.hs`.
