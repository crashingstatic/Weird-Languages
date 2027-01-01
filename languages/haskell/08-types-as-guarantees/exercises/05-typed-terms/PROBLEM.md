# Exercise 05: Typed Terms

## What you're learning

In 02/08 you needed two types, `Expr` and `Cond`, so that nobody could write `(a < b) + 1`.
That worked, but it splits a language into pieces that can't mix. A choice such as
`c ? x : y` gives a number or a truth value, depending on `x` and `y`. Where would it go?

A **GADT** lets each constructor say which type it makes:

```haskell
data Question a where
  YesNo   :: String -> Question Bool
  HowMany :: String -> Question Int

ask :: Question a -> IO a
```

`ask (YesNo "Ready?")` gives a `Bool`, and `ask (HowMany "Eggs?")` gives an `Int`. The type of
the question says which.

Your terms can work the same way. `Term Int` is a term that gives a number, and `Term Bool` is
one that gives a truth value. Then you can write an evaluator with this type:

```haskell
value :: Int -> Term a -> a
```

The `Int` is the program's one input. Your Lisp in Clojure could run `(+ 1 true)`, and it
crashed while it ran. Here there's no error case for that, because there's no such term.

## The problem

1. Some of the constructors in the starter promise too much. `Number 5` can be a
   `Term Bool`, and then `value` can't be written, because it would have to turn 5 into a
   truth value. Fix their types.
2. Write `value`.
3. Write `simplify`, which works out everything that doesn't depend on the input. So
   `1 + 2 < 5` becomes `Truth True`, and `Input + (1 + 2)` becomes `Input + 3`. A `Choose`
   with a known answer becomes the part that it picks.

## The interface

```haskell
value    :: Int -> Term a -> a
simplify :: Term a -> Term a
```

## Hints

- Use `arith` and `rel` from 02/08.
- In `value`, each equation has a different type on the right. That's fine. Write the type
  signature as it is, because GHC can't guess it.
- If GHC says "Couldn't match type ‘a’ with ‘Int’", one of your constructors still promises
  too much.

## Run the tests

From `languages/haskell/`:

```bash
./check 08/05
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A08/Ex05TypedTerms.hs`.
