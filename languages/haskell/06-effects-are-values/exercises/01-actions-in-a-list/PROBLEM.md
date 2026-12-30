# Exercise 01: Actions in a List

## What you're learning

So far, nothing you've written could print, read a file or ask for the time. A Haskell
function can only compute its result. So how does a program do anything?

An **action** is an ordinary value that *describes* something to do. `putStrLn "hello"`
doesn't print. It's a value of type `IO ()`, which you can put in a list, pass to a function,
or throw away. Something happens only when the action becomes part of `main`, the one action
that the program runs.

- `IO a` is an action that gives an `a` when it's run.
- `()` is a type with a single value, also written `()`. An `IO ()` has nothing useful to
  give back, like `void`.
- `first >> second` is an action that does one, then the other.
- `pure ()` is the action that does nothing.

In the languages you know, writing `save()` in a list runs it on the spot, so you wrap it in
a closure. Here there's nothing to wrap.

## The problem

Fill in the blanks. `chosen` picks actions from a menu, `inOrder` makes one action out of a
list of them, and `times` repeats an action.

`inOrder` and `times` are a sequence and a loop, and neither is built into the language.
You're writing them as ordinary functions.

## The interface

```haskell
type Menu = [(String, IO ())]

chosen  :: [String] -> Menu -> [IO ()]
inOrder :: [IO ()] -> IO ()
times   :: Int -> IO () -> IO ()
```

## Hints

- `inOrder` is a fold, like the ones from aspect 01. What combines two actions, and what do
  you start from when there are none?
- An operator needs parentheses when you pass it to a function: `foldr (+) 0`.
- `replicate n x` is a list of `n` copies of `x`.

## Run the tests

From `languages/haskell/`:

```bash
./check 06/01
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A06/Ex01ActionsInAList.hs`.
