# Aspect 06: Effects Are Values

## What this teaches

An action is an ordinary value that describes something to do. You'll put actions in lists,
write your own loops, and then write "and then" for several types: ones that can fail, that
have many answers, that carry a state, and that read text. It's the same small interface
every time, and `do` works for all of them.

By the end, you'll have a parser for your language, tested on random programs.

## Why it matters

Exceptions, mutable variables, generators, `async`: most languages build each of these in, and
you wait for the next one. In Clojure, you could add one with a macro. Here they're libraries
of ordinary functions, and you'll write four of them.

It also keeps you honest. If a function can do I/O, its type says `IO`. If it doesn't, you
can call it a million times in a test and nothing outside will notice.

## SICP mapping

Chapter 3.1 (assignment and local state), as a contrast: you get the convenience of state,
and nothing is ever modified. Chapter 4.3 (nondeterministic computing): SICP rewrites
the interpreter that you built in Clojure, so that it searches for answers. In exercises 06
and 07, that's a library.

## Prerequisites

Aspects 01 to 05.

## Vocabulary introduced

- `IO`, `()`: an action, and the value of one that has nothing to give
- `>>`, `>>=` (bind), `pure`: do one and then another, go on with the result, and wrap a
  plain value
- `Monad`: a type with `>>=` and `pure`
- **`do` notation**: another way to write `>>=`
- `Applicative`, `<$>`, `<*>`, `<*`, `*>`, `<$`: combine steps that don't depend on each
  other
- `Traversable`, `traverse`: do a step for every item
- `Alternative`, `empty`, `<|>`, `guard`, `many`, `some`: failing, and trying something else
- `State`, `get`, `put`: steps that share a state
- **Parser combinators**: small parsers that you combine into larger ones

## Exercises

1. **Actions in a List:** pick actions, and write a loop as a function
2. **And Then:** three types, one idea, and no more staircase
3. **Do Notation:** the idea gets a name and a syntax
4. **State from Scratch:** mutable variables, in ten lines
5. **One Traverse:** validate, look up, count and read files with the same function
6. **Multiple Dwelling:** SICP's logic puzzle, written down as its rules
7. **Search in Any Order:** an endless search that finds its answers
8. **Parser Core:** a parser is a value
9. **Parse Expressions:** precedence, one line per level
10. **Parse Programs:** the whole language, checked by a law

## When you're done

When you see `>>=`, you read "and then", and you ask what "then" means for this type. You
know why a `do` block can fail, or have many answers, without saying so anywhere in its
lines. The next aspect combines several effects in one program.

## Where to go deeper

- "Monads for functional programming" (Wadler, 1995): state, failure, and a parser
- *Programming in Haskell* (Hutton), chapters 10, 12 and 13
- "Monadic Parsing in Haskell" (Hutton and Meijer, 1998): eight pages, and close to
  exercises 08 and 09
- For real parsers, the `megaparsec` library works the same way and gives good error
  messages
