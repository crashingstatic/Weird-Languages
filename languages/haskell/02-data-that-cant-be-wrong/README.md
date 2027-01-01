# Aspect 02: Data That Can't Be Wrong

## What this teaches

Describe exactly the values that make sense, and no others. The compiler then checks that
every function handles all of them. You'll choose types that can't hold a contradiction,
return errors as ordinary values, hide a constructor so that every value of a type is
valid, and start the small language that runs through the rest of the module.

## Why it matters

A struct with three booleans has eight states, and so does a Clojure map with three
optional keys. Perhaps four of them make sense. The other four are bugs waiting for a
caller. The usual answer is to check for them everywhere. Here you choose a type that can't
express them, and the checks disappear.

Exercise 04 shows this on a C struct you've probably seen many times.

## SICP mapping

Chapters 2.1 and 2.3: data abstraction and symbolic data. SICP hides a representation
behind constructor and selector functions, and trusts everyone to use them, as you did in
Clojure's 04/05. Here the compiler enforces the barrier.

## Prerequisites

Aspect 01.

## Vocabulary introduced

- `data` and **constructor**: a new type, and the ways to build it
- `deriving`: asking GHC to write `==`, `show` and similar functions for you
- **Exhaustive matching**: handling every constructor, and the warning when you don't
- **Record**: a constructor whose fields have names
- `Either`, `Left`, `Right`: an answer, or the reason there isn't one
- `newtype`: a type with one constructor and one field
- **Export list**: the names other modules can see
- **Recursive type**: a type that refers to itself
- `Ord a =>`: a type whose values have an order

## Exercises

1. **Traffic Light:** a type with exactly three values
2. **Shapes:** constructors that carry data, and a shape made of shapes
3. **A New Constructor:** let warnings lead you to the code that has to change
4. **Impossible States:** turn a C struct into a type that can't contradict itself
5. **Errors with Reasons:** read settings, or say exactly what's wrong
6. **Valid Ports Only:** hide a constructor, so every `Port` is a real port
7. **A Search Tree:** a type that refers to itself, and how to delete from it
8. **Expressions:** the arithmetic and conditions of your own language
9. **Statements:** assignment, `if`, `while` and `assert`, without changing anything
10. **Simplify:** shrink an expression and keep its meaning

## When you're done

You can turn "this must never happen" into a type where it can't. When you add a case to a
type, you let GHC tell you what else to change. You've written an interpreter for a small
language, and every later aspect uses it.

## Where to go deeper

- "Parse, don't validate" (Alexis King, 2019): the idea behind exercises 05 and 06, in
  more depth
- *Programming in Haskell* (Hutton), chapter 8
- SICP 2.3.2, "Example: Symbolic Differentiation": another function that rewrites
  expressions
