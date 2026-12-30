# Exercise 03: Instances from Instances

## What you're learning

An instance can depend on others:

```haskell
instance Encode a => Encode [a] where ...
```

Read it as "if `a` can be encoded, then so can a list of `a`". GHC combines such rules by
itself. When you encode a list of pairs of a `Word16` and a `Bool`, it needs four instances,
and it finds and connects them while compiling. If one is missing, the program doesn't
compile.

## The problem

`Encode` is a class of types that can be written as bytes. The simple types are done. Fill
in the two that contain other types:

- A pair is its first part followed by its second part.
- A list starts with one byte that holds the number of items. After that come the items.

`Word8` is an unsigned byte, and `Word16` has two bytes. You can assume that a list has at
most 255 items.

In the next exercise, you'll read these bytes back.

## The interface

```haskell
class Encode a where
  encode :: a -> [Word8]   -- encode (True, 258 :: Word16) is [1, 1, 2]
```

## Hints

- You may call `encode` on the parts, whatever types they have. That's what the condition
  before `=>` gives you.
- `concatMap` applies a function that gives lists, and joins the results.

## Run the tests

From `languages/haskell/`:

```bash
./check 04/03
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A04/Ex03InstancesFromInstances.hs`.
