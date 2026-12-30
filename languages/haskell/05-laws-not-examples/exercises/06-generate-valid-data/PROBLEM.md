# Exercise 06: Generate Valid Data

## What you're learning

QuickCheck can make random numbers and lists by itself. For your own types, you say how. A
`Gen a` is a recipe for random values of type `a`:

| Recipe | Gives |
|---|---|
| `arbitrary` | any value of a type that has an `Arbitrary` instance |
| `choose (1, 6)` | a number from 1 to 6 |
| `elements "abc"` | one of these items |
| `oneof [g, h]` | a value from one of these recipes |
| `listOf g` | a list of values from `g` |
| `fmap f g` | a value from `g`, changed by `f` |

`Gen` is a `Functor`, which is why `fmap` works on it.

`forAll g law` tests a law with values from `g`.

## The problem

Laws about search trees need random search trees. You could make random trees and keep only
the valid ones with `==>`. But nearly every random tree is out of order. The ones that
survive are nearly all empty or have one value, so your law would pass without testing much.
Fuzzers have the same problem when every random file is rejected at the first checksum.

1. Write `valid`, which checks the promise that every search tree makes.
2. Write `searchTrees`, which makes only valid trees, and reasonably large ones.
3. Finish `insertLaw`. It must accept the `insert` that you wrote in exercise 02/07, and
   catch one that goes wrong only three levels down.

Look at what your recipe makes before you trust it:

```
$ ./check --ghci 05/06
ghci> sample searchTrees
```

## The interface

```haskell
valid       :: SearchTree Int -> Bool
searchTrees :: Gen (SearchTree Int)
insertLaw   :: (Int -> SearchTree Int -> SearchTree Int) -> Property
```

## Hints

- For `valid`, comparing each value with the two below it isn't enough. `toSortedList` from
  02/07 lists the values from left to right, whether or not they're in order.
- QuickCheck can already make random lists of numbers. You have a function that turns a list
  into a search tree.
- To see how large your trees are while a law runs, wrap its result:
  `classify (length (toSortedList tree) >= 5) "5 values or more" (...)`. `quickCheck` then
  prints a percentage.

## Run the tests

From `languages/haskell/`:

```bash
./check 05/06
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A05/Ex06GenerateValidData.hs`.
