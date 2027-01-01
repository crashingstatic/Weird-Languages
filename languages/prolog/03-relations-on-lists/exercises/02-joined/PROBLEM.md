# Exercise 02: Joined

## What you're learning

In Haskell, this is how you join two lists:

```haskell
[]       ++ ys = ys
(x : xs) ++ ys = x : (xs ++ ys)
```

It says what `xs ++ ys` *is*. Two lists go in, and one comes out.

A predicate has no value, so nothing can stand where `(xs ++ ys)` stands. What you can say is when
three lists belong together. **Haskell declares what values are. Prolog declares what relations
hold.** That sounds like a small difference, until you ask.

## The problem

Fill in both rules of `joined(Xs, Ys, Zs)`: Zs is Xs followed by Ys.

Then ask it the four questions below. In Haskell that's four functions.

```prolog
joined([a, b], [c], Zs)      % join
joined(Xs, [c], [a, b, c])   % remove from the end
joined([a], Ys, [a, b, c])   % remove from the front
joined(Xs, Ys, [a, b, c])    % every way to split
```

## The interface

```prolog
joined(?Xs, ?Ys, ?Zs)
```

The library has the same predicate, called `append/3`. Write your own here. From exercise 03 on
you can use either.

## Run the tests

From `languages/prolog/`:

```bash
./check 03/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 03/02`.
