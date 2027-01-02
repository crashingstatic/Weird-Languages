# Exercise 05: Errors with Reasons

## What you're learning

`Maybe` says that there may be no answer. `Either` says why:

```haskell
data Either problem answer = Left problem | Right answer
```

By convention `Right` holds the answer, as in "the right one". Since `Left` can carry any
type, you can give errors a type of their own, instead of a string that callers have to
search.

You'll also use a **record**, which is a constructor whose fields have names.
`Config {port = 443, workers = 8}` builds one, and `port config` reads a field.

## The problem

Settings arrive as text, for example `[("port", "443"), ("workers", "8")]`. Turn them into
a `Config`, or say exactly what's wrong.

`numberFrom low high name settings` looks up one setting. It gives:

- `Left (Missing name)` if it isn't there;
- `Left (NotANumber name text)` if it isn't a whole number;
- `Left (OutOfRange name n)` if it's below `low` or above `high`;
- `Right n` otherwise.

`readConfig settings` reads `"port"`, from 1 to 65535, then `"workers"`, from 1 to 64. If
both are wrong, it reports the port.

Once you have a `Config`, no other code needs to check these numbers again.

The starter imports `readMaybe`. Nothing that you pass to it says that you want an `Int`.
How does it know?

## The interface

```haskell
numberFrom :: Int -> Int -> String -> Settings -> Either Problem Int
readConfig :: Settings -> Either Problem Config
```

## Hints

- Search [Hoogle](https://hoogle.haskell.org) for `readMaybe`, and for
  `Eq a => a -> [(a, b)] -> Maybe b`.
- A `case` can have guards: `Just n | n < low -> ...`.
- Passing a `Left` along by hand is repetitive. Aspect 06 fixes that.

## Run the tests

From `languages/haskell/`:

```bash
./check 02/05
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A02/Ex05ErrorsWithReasons.hs`.
