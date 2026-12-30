# Exercise 05: One Traverse

## What you're learning

"Do this for every item" is a loop in most languages, and what the loop looks like depends
on what can happen. It returns early if a step can fail. It has a counter if you're counting.
It has `await` in it if the step is asynchronous.

Haskell has one function for all of them:

```haskell
traverse :: (Traversable t, Applicative f) => (a -> f b) -> t a -> f (t b)
```

It visits every item from left to right and does the step for each. `f` can be `Maybe`,
`Either`, `State`, `IO` or anything else with `pure` and `<*>`, and that decides what
happens along the way. `t` can be a list, or a type of your own.

You met `<$>` and `<*>` in aspect 05, for random values. They're general: `<$>` is `fmap`,
and `f <$> a <*> b` does `a`, then `b`, and gives both results to `f`.

## The problem

1. Write `traverse` for your tree of choices, so that `t` can be a `Tree`.
2. Write the four functions, each with `traverse`:
   - `allPorts` checks numbers. One bad number means there's no result.
   - `lookupAll` looks up names. If any is missing, it says which one came first.
   - `numberedFrom` numbers everything in *any* structure. It uses the `State` from
     exercise 04.
   - `totalLength` reads files. The function that reads one is an argument, so the tests
     don't need real files.

Compare `numberedFrom` with your `numbered` from exercise 04. It does the same thing, and
doesn't mention trees.

## The interface

```haskell
allPorts     :: [Int] -> Maybe [Port]
lookupAll    :: [(String, a)] -> [String] -> Either String [a]
numberedFrom :: Traversable t => Int -> t a -> t (Int, a)
totalLength  :: (FilePath -> IO String) -> [FilePath] -> IO Int
```

## Hints

- For the tree, compare with your `fmap` from 04/06. `Fork (fmap f left) (fmap f right)`
  becomes `Fork <$> ... <*> ...`.
- For `Dead` there's nothing to do, and you still need a result: `pure Dead`.
- For the others, first ask what happens to *one* item. `traverse` does the rest.
- `FilePath` is another name for `String`.

## Run the tests

From `languages/haskell/`:

```bash
./check 06/05
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A06/Ex05OneTraverse.hs`.
