# Exercise 09: Numbers or Ranges

## What you're learning

Ask what `x * 256 + y` is when `x` and `y` are bytes. You could try all 65,536 pairs. Or you
could run the same expression on **ranges**: if `x` is from 0 to 255, then `x * 256` is from
0 to 65,280, and so on up to the answer, 0 to 65,535.

Compilers and program analyzers do this all the time. Usually it means a second evaluator,
written for ranges, that has to be kept in step with the first one. Someone fixes a bug in
one and forgets the other.

Here there's only one evaluator. It doesn't know what kind of values it works with, and the
type you ask for decides.

## The problem

`Domain` is the class of types that your language can use as its numbers. `number` turns a
number from the program into a value, and `combine` does arithmetic.

1. Write `instance Domain Int`, which is ordinary arithmetic.
2. Write `instance Domain Interval`, using the type from exercise 03/10. A number is a range
   that holds only itself. Combining two ranges gives the smallest range that holds every
   result you could get by picking one number from each. Ranges can hold negative numbers.
   You've done addition and multiplication of ranges in Clojure (04/09). Subtraction is new.
   Try an example on paper first.
3. Write `evalIn`. Start from your `evalExpr` in exercise 02/08, and compare the types:

   ```haskell
   evalExpr ::             Store Int -> Expr -> Either Fault Int
   evalIn   :: Domain v => Store v   -> Expr -> Either Fault v
   ```

Don't worry about results too large for an `Int`.

## The interface

```haskell
class Domain v where
  number  :: Int -> v
  combine :: ArithOp -> v -> v -> v

-- instances for Int and Interval

evalIn :: Domain v => Store v -> Expr -> Either Fault v
```

A range is sometimes wider than it has to be. For `x - x`, with `x` from 0 to 9, you'll get
-9 to 9. `evalIn` sees two ranges and can't tell that they're the same variable. That's fine:
a range must never leave out a possible result, but it may include some that can't happen.

## Run the tests

From `languages/haskell/`:

```bash
./check 04/09
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A04/Ex09NumbersOrRanges.hs`.
