# Exercise 02: Lift

## What you're learning

`StateT Int IO` keeps a number, and can do I/O. The two kinds of steps have different types:

```haskell
get              :: StateT Int IO Int
printLine "hi"   :: IO ()
```

Only the first fits into a `StateT Int IO` block. For the second there's `lift`, which takes
a step from the level below and makes it fit:

```haskell
lift (printLine "hi") :: StateT Int IO ()
```

That's all it does. In exercise 01, `lift (Left message)` did the same with a failure.

## The problem

Fill in the blanks.

- `printNumbered` prints lines with numbers in front. The state is the next number.
- `askUntil` asks a question until it gets a good answer. The state counts how often it
  asked.

The functions that print and ask are arguments, so the tests can pass in their own.

## The interface

```haskell
printNumbered :: (String -> IO ()) -> [String] -> StateT Int IO ()
askUntil      :: (String -> Maybe a) -> IO String -> StateT Int IO a
```

## Hints

- For each step, ask which level it belongs to. Does it use the state, or does it do I/O?
- `askUntil` is a loop, so the last blank is a call to itself. That call already has the
  right type, and needs no `lift`.

## Run the tests

From `languages/haskell/`:

```bash
./check 07/02
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A07/Ex02Lift.hs`.
