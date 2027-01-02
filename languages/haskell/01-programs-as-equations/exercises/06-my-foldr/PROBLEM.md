# Exercise 06: The Pattern Behind the Pattern

## What you're learning

`foldr` looks like the `reduce` that you wrote in Clojure (02/06). It takes a function, a
value and a list, and boils the list down to one result. But it isn't the same function:

```
(reduce - 0 [10 3 2])      gives -15
foldr (-) 0 [10, 3, 2]     gives 9
```

Every list is made of two pieces, `:` and `[]`. `foldr` replaces them:

```haskell
1 : (2 : (3 : []))        -- the list [1, 2, 3]
f 1 (f 2 (f 3 end))       -- foldr f end [1, 2, 3]
```

`:` becomes `f`, and `[]` becomes `end`.

## The problem

1. Write `myFoldr`.
2. Write `map`, `filter` and `takeWhile` with it, as `mapByFold`, `filterByFold` and
   `takeWhileByFold`. None of them should call itself. `takeWhile even [2, 4, 5, 6]` is
   `[2, 4]`: it keeps the items up to the first one that fails.

The function you give to `myFoldr` takes one item and **the finished answer for the rest
of the list**. It never sees the list.

## The interface

```haskell
myFoldr         :: (a -> b -> b) -> b -> [a] -> b
mapByFold       :: (a -> b) -> [a] -> [b]
filterByFold    :: (a -> Bool) -> [a] -> [a]
takeWhileByFold :: (a -> Bool) -> [a] -> [a]
```

The type of `myFoldr` is worth reading slowly. `a` is an item and `b` is an answer.

## Constraints

- Don't use `foldr`, `foldl`, `map`, `filter`, `takeWhile` or `span`.

## Hints

- `\x y -> 10 * x + y` is Clojure's `(fn [x y] (+ (* 10 x) y))`. You can also name a
  function under `where`.
- If the numbers come out grouped the wrong way, compare your code with the picture
  above. `f 1` is on the outside.

## Run the tests

From `languages/haskell/`:

```bash
./check 01/06
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex06MyFoldr.hs`.
