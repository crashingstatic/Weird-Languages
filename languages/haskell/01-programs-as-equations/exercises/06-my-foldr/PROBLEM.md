# Exercise 06: The Pattern Behind the Pattern

## What you're learning

You've now written the same function three times. `countWhere`, `myMap` and `myFilter`
walk a list the same way and differ only in how they add one item to the answer.
`foldr` is the part they share.

Think of it as replacing the two pieces every list is made of:

```haskell
1 : (2 : (3 : []))        -- the list [1, 2, 3]
f 1 (f 2 (f 3 end))       -- foldr f end [1, 2, 3]
```

`:` becomes `f`, and `[]` becomes `end`. With `(+)` and `0`, that's a sum.

## The problem

1. Write `myFoldr`.
2. Rewrite `countWhere`, `map` and `filter` with it, as `countByFold`, `mapByFold` and
   `filterByFold`. None of these three should call itself.

The function you give to `myFoldr` takes one item and **the finished answer for the rest
of the list**. It never sees the list.

## The interface

```haskell
myFoldr      :: (a -> b -> b) -> b -> [a] -> b
countByFold  :: (a -> Bool) -> [a] -> Int
mapByFold    :: (a -> b) -> [a] -> [b]
filterByFold :: (a -> Bool) -> [a] -> [a]
```

The type of `myFoldr` is worth reading slowly. `a` is an item and `b` is an answer.

## Constraints

- Don't use `foldr`, `foldl`, `map` or `filter`.
- `countByFold`, `mapByFold` and `filterByFold` use `myFoldr` and don't call themselves.

## Hints

- You can write a small function where you need it: `\x rest -> f x : rest`. The `\`
  stands for lambda. You can also name it under `where`.
- If the numbers come out grouped the wrong way, compare your code with the picture
  above. `f 1` is on the outside.

## Run the tests

From `languages/haskell/`:

```bash
./check 01/06
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex06MyFoldr.hs`.
