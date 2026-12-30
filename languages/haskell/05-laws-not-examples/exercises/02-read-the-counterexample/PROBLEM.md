# Exercise 02: Read the Counterexample

## What you're learning

When a law fails, one of two things is wrong: the code or the law. The counterexample tells
you which.

QuickCheck also **shrinks** it. The input that failed first may be a list of forty random
strings. QuickCheck keeps trying smaller versions that still fail, and shows you the last
one. In a good report, everything you see matters.

A law can have a condition, written with `==>`. Inputs that don't meet it are skipped:

```haskell
splitUndoesJoin fields = safe fields ==> fromLine (toLine fields) == fields
```

## The problem

A program writes log lines by joining fields with commas, and reads them back by splitting
at commas. The law says that this gives back the same fields. As it stands, that's false.

1. Run the test, and read the counterexample in the first failure.
2. Work out why the law fails for it, and change `safe` to leave out such cases.
3. Repeat until the law holds.

Leave out only what you must. The last two tests check both sides: nothing unsafe may be
called safe, and nothing safe may be called unsafe. `safe` must look at the fields
themselves, and not call `fromLine` to find out.

When you're done, look at your condition again. In a real program, someone must make sure
that it's true. If nobody does, a user name with a comma in it can add a field to your log.

## The interface

```haskell
safe            :: [String] -> Bool
splitUndoesJoin :: [String] -> Property   -- given
```

## Hints

- `toLine []` and `toLine [""]` are both the empty text.
- `all` checks every item of a list. A `String` is a list of characters, so `elem` and
  `notElem` work on it.

## Run the tests

From `languages/haskell/`:

```bash
./check 05/02
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A05/Ex02ReadTheCounterexample.hs`.
