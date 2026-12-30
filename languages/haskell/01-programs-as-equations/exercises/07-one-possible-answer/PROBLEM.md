# Exercise 07: One Possible Answer

## What you're learning

A general type is a strong promise. The less a function knows about its arguments, the
less it can do with them, and the more its type tells you.

## The problem

Start with what this costs in a language you know. Here is a Java signature:

```java
static <A, B> A always(A a, B b)
```

What does it do? It probably returns `a`. But it could also return `null`, write `b` to a
log, check `a instanceof String` and act differently, or change a field somewhere. The
signature allows all of that, so you have to read the body, and the body of everything it
calls.

Now the Haskell version:

```haskell
always :: a -> b -> a
```

It can't return null, because there isn't one. It can't log anything, because its type
doesn't mention effects. It can't ask what `a` really is. If it returns at all, it
returns its first argument. **You know what it does without seeing it.**

Implement six functions from their types alone. Then notice something about the tests:
once your code compiles, they have almost nothing left to catch.

## The interface

```haskell
swapArgs :: (a -> b -> c) -> b -> a -> c
always   :: a -> b -> a
pipe     :: (a -> b) -> (b -> c) -> a -> c
both     :: (a -> b) -> (a -> c) -> a -> (b, c)
unpack   :: (a -> b -> c) -> (a, b) -> c
share    :: (a -> b -> c) -> (a -> b) -> a -> c
```

`(b, c)` is a pair. You build one by writing `(x, y)`, and take one apart by writing the
same thing as a pattern.

## Hints

- Name the arguments, leave a blank on the right, and run the test:
  `swapArgs f b a = _`. GHC lists what you have and says what it needs. Fill in part of
  the answer, such as `f _ _`, and ask again.
- GHC may suggest a standard function that already does the job. It found it by type
  alone, which is the point of this exercise. Write your own anyway.
- GHC also suggests the function you're writing. `always = always` has the right type, and
  it runs forever. That's the gap in the promise: a type doesn't say that a function
  finishes.

## To think about

How many different functions could have each of these types?

- `a -> a -> a`
- `a -> b`
- `[a] -> [a]`

The last has many answers, but they share a limit. What can none of them do?

<details>
<summary>Answers</summary>

- `a -> a -> a` has two: return the first argument, or return the second.
- `a -> b` has none that returns. It would have to make a `b` out of nothing.
- `[a] -> [a]` can reorder, drop and repeat items. It can't add an item that wasn't in
  the list, or choose items by their value.

These answers leave out functions that crash or never finish. Those can have any type.

</details>

## Run the tests

From `languages/haskell/`:

```bash
./check 01/07
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A01/Ex07OnePossibleAnswer.hs`.
