# Exercise 09: Maybe Instead of Null

## What you're learning

Haskell has no null, and no `nil`. In Clojure, `(first [])` was `nil`, and nobody noticed
until `(inc nil)` threw somewhere else. Here, a function that might have no answer says so
in its type, with `Maybe a`. Its value is either `Just x` or `Nothing`, and you can't use
the `x` until you've checked which one you have.

You check with `case`, which matches patterns anywhere, not only at the top of a
function:

```haskell
case safeHead scores of
  Nothing -> "no scores yet"
  Just best -> "the best is " ++ show best
```

## The problem

Write three small functions, then one that needs them all.

- `safeHead list` is the first item, if there is one.
- `safeDiv n d` is `` n `div` d ``, if there's an answer. `div` rounds down, so
  `` (-7) `div` 2 `` is `-4`. In C it would be `-3`. **Dividing by zero isn't the only
  case with no answer.** There's one other pair of `Int`s. Search for: integer division
  overflow. (Put parentheses around a negative number when you pass it: `safeDiv 7 (-2)`.)
- `firstMatch test list` is the first item that passes the test, if any does.
- `fullBoxes catalog item count` says how many full boxes `count` items will fill.
  The catalog lists each product with the box sizes it ships in, preferred size first:

  ```haskell
  [("mug", [6, 12]), ("poster", []), ("rug", [0, 4])]
  ```

  Always use the preferred size. 20 mugs fill 3 boxes of 6, so the answer is `Just 3`.
  If a product appears twice, use its first entry. The answer is `Nothing` if the product
  isn't listed, has no sizes, or has a preferred size of 0.

`fullBoxes` will probably end up as a `case` inside a `case`, with `Nothing -> Nothing`
more than once. Leave it like that. Exercise 06/02 starts from this code and flattens it.

## The interface

```haskell
safeHead   :: [a] -> Maybe a
safeDiv    :: Int -> Int -> Maybe Int
firstMatch :: (a -> Bool) -> [a] -> Maybe a
fullBoxes  :: [(String, [Int])] -> String -> Int -> Maybe Int
```

## Run the tests

From `languages/haskell/`:

```bash
./check 01/09
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex09MaybeInsteadOfNull.hs`.
