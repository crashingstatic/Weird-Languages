# Exercise 07: A Search Tree

## What you're learning

A type can refer to itself. That's all a tree needs: no null pointers and no node class.

```haskell
data SearchTree a = Empty | Node (SearchTree a) a (SearchTree a)
```

You built this tree in Clojure (04/08) from maps, with `nil` for the empty one. Nothing
checked what a node looked like, and `<` only took numbers. This one can hold anything that
has an order.

## The problem

Write five functions for a binary search tree without duplicates. You wrote the first three
in Clojure.

- `insert value tree` adds a value in the right place. If it's already there, the tree
  stays the same.
- `member value tree` says whether the value is in the tree. Follow one path down, and
  don't search both sides.
- `toSortedList tree` gives every value in order.
- `fromList list` builds a tree from a list.
- `delete value tree` takes a value out. If it isn't there, the tree stays the same. When
  the value has trees on both sides, what takes its place?

You don't need to balance the tree.

## The interface

```haskell
insert       :: Ord a => a -> SearchTree a -> SearchTree a
member       :: Ord a => a -> SearchTree a -> Bool
toSortedList :: SearchTree a -> [a]
fromList     :: Ord a => [a] -> SearchTree a
delete       :: Ord a => a -> SearchTree a -> SearchTree a
```

`Ord a =>` means that `a` can be compared with `<` and `>`. `toSortedList` doesn't need
it, because the tree is already in order.

This type can still hold a badly ordered tree: `Node (Node Empty 9 Empty) 1 Empty`
compiles. In aspect 05 you'll write a generator that only makes good ones.

## Hints

- `insert new tree@(Node left x right)` names the whole tree *and* its parts.

## Run the tests

From `languages/haskell/`:

```bash
./check 02/07
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A02/Ex07SearchTree.hs`.
