# Exercise 06: Valid Ports Only

## What you're learning

In exercise 04, the shape of the type ruled out bad values. Some rules can't be drawn that
way. A port is a number from 1 to 65535, and no list of constructors says that nicely.

In Clojure, `make-rat` reduced every fraction to its lowest terms (04/05), and the other
functions relied on that. Nothing stopped a caller from skipping `make-rat` and building the
data by hand. Here the compiler can stop them, because a module chooses what it exports:

```haskell
module Network (Port (..), makePort) where
```

This exports the type `Port` *and* its constructor, so any module can write `Port 99999`.

## The problem

1. Fix the export list, so that other modules can't build a `Port` themselves.
2. Write `makePort`, which accepts 1 to 65535.
3. Write `portNumber`, which gives the number back.
4. Write `nextPort`. The port after 65535 isn't 65536, because that isn't a port.

One test forges `Port 99999` in another module, and passes only if GHC **rejects** it.

## The interface

```haskell
makePort   :: Int -> Maybe Port
portNumber :: Port -> Int
nextPort   :: Port -> Maybe Port
```

`newtype` is `data` for a type with exactly one constructor and one field. It costs
nothing at run time: a `Port` is stored as a plain `Int`.

## Hints

- Search for: Haskell export list, abstract type.
- Inside this module you can still build a `Port` directly, so the compiler won't save you
  here. Which of your own functions can you reuse to stay safe?

## Run the tests

From `languages/haskell/`:

```bash
./check 02/06
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A02/Ex06ValidPortsOnly.hs`.
