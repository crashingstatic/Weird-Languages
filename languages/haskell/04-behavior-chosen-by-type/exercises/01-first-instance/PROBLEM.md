# Exercise 01: Your First Instance

## What you're learning

A **type class** is a list of functions that a type can support. You've used three: `Eq`
has `==`, `Show` has `show`, and `Ord` has `compare`, `<`, `max` and others.

An **instance** says how one type supports them:

```haskell
instance Ord Version where
  compare (Version a b c) (Version x y z) = ...
```

This looks like implementing a Java interface, with one difference that will matter more
and more: the instance is separate from the type. You can add one to a type you didn't
write, and the type doesn't have to know.

## The problem

Compare versions such as 9.10.3. The major number counts first, then the minor number, then
the patch. Comparing them as text would put 9.10 before 9.9.

Fill in the blanks in `compare`, and the one in `tooOld`.

You only write `compare`. `Ord` defines `<`, `>`, `max` and `min` with it, and `sort` and
`maximum` work for anything that has an `Ord` instance. The tests use them on your type.

## The interface

```haskell
compare :: Version -> Version -> Ordering   -- LT, EQ or GT
tooOld  :: Version -> [Version] -> [Version]
```

## Hints

- The blanks in `compare` have the type `Ordering`. `Int` already has an `Ord` instance, so
  you can compare the parts.
- `deriving (Ord)` would have written this instance for you, because it compares fields from
  left to right. You write your own when that isn't the order you want.

## Run the tests

From `languages/haskell/`:

```bash
./check 04/01
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A04/Ex01FirstInstance.hs`.
