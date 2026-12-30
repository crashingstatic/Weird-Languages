# Exercise 01: Two Effects at Once

## What you're learning

In aspect 06, a step could keep a state, *or* it could fail. Most real code needs both.

`StateT s m a` is a step that keeps a state of type `s` on top of another kind of step, `m`.
So `StateT [Int] (Either String)` has a stack of numbers, and can stop with a message. You
use it like the parts it's made of: `get` and `put` for the state, `do` for the order, and
the first failure ends it.

You've made one of these by hand. The `Parser` from 06/08 keeps a text and can fail.

## The problem

Finish a calculator that reads its operators after their numbers: `2 3 + 4 *` means
`(2 + 3) * 4`. A number goes on a stack. An operator takes two numbers off and puts the
result on.

Fill in the blanks. The messages are `"the stack is empty"` and `"division by zero"`.

`StateT`, `get` and `put` come from the `mtl` library here. They work like the ones you
wrote.

## The interface

```haskell
type Calculator = StateT [Int] (Either String)

push      :: Int -> Calculator ()
pop       :: Calculator Int
step      :: String -> Calculator ()
calculate :: String -> Either String Int
```

## Hints

- `stop message` ends the calculation, and it fits wherever a `Calculator` step does.
- `runStateT step stack` runs a step and gives the result and the new stack.
  `evalStateT step stack` gives only the result.

## Run the tests

From `languages/haskell/`:

```bash
./check 07/01
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A07/Ex01StackTwoEffects.hs`.
