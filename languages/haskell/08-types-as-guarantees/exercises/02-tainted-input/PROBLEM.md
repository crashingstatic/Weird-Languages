# Exercise 02: Tainted Input

## What you're learning

SQL injection happens when text from a user reaches a query without being escaped. The fix
is one function call. The bug is that somebody forgot it, in one place out of two hundred.

A unit was a fact about a number. "This was escaped" is a fact about a text, and you can put
it in the type the same way:

```haskell
fromUser :: String -> Text Raw
escape   :: Text Raw -> Text Safe
findUser :: Text Safe -> String
```

Security tools call this taint tracking, and they do it by searching your code for paths
that skip the escape. Here the compiler does it on every build.

This only works if nobody can write `Text "..."` and call it safe. So the module doesn't
export the constructor, like `Port` in 02/06.

## The problem

1. Give the functions types that force user input through `escape` before it can reach
   `findUser`. Escaping twice is a bug too, because the user's name would be stored as
   `O''''Brien`.
2. Fill in the two blanks.

One of the four types is already right. `forLog` takes any text, because it doesn't care.

## The interface

```haskell
fromUser :: String -> Text ...
escape   :: Text ... -> Text ...
findUser :: Text ... -> String
forLog   :: Text any -> String
```

## Hints

- `concatMap` applies a function that gives a list to each item, and joins the results.
- A quote as a `Char` is written `'\''`.

## How far can you trust it?

In real code, don't escape. Use a library that sends the values separately from the query.
The same types work there. And there's still a way to turn `Raw` into `Safe` without
`escape`. Exercise 08 shows it, and closes it.

## Run the tests

From `languages/haskell/`:

```bash
./check 08/02
```

**Your working file:** [starter.hs](starter.hs) in this folder, which is a link to
`src/A08/Ex02TaintedInput.hs`.
