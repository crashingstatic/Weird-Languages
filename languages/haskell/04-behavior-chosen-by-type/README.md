# Aspect 04: Behavior Chosen by Type

## What this teaches

A type class connects a type to its behavior, and the compiler works out which behavior you
need, even from the type of the *result*. You'll write instances for existing classes, make
classes of your own, let GHC assemble a decoder from the type you ask for, and write one
evaluator that gives a number, a range or a formula.

## Why it matters

An object carries its methods, so there must be an object first. A Clojure protocol has the
same limit, because it looks at its first argument. A type class doesn't need one. That
lets a function decide what to do from the type its caller wants, and lets one piece of
code mean different things.

Exercises 09 and 10 are the center of the module. You write an evaluator once. On numbers it
runs a program, on ranges it says what could happen, and on formulas it becomes the first
half of a bug finder.

## SICP mapping

Chapters 2.4 and 2.5: multiple representations and generic operations. SICP builds a table
from operations and types to code, and looks things up while the program runs, as you did in
Clojure's 05/09 and 05/10. Here the compiler keeps the table, and a missing entry is a
compile error. Interval arithmetic, from SICP 2.1.4, returns in exercise 09.

## Prerequisites

Aspects 01 to 03.

## Vocabulary introduced

- `class`, `instance`: a list of functions, and how one type supports them
- `Ordering`, `compare`: the result of a comparison
- `Semigroup`, `<>`: things you can combine
- `Monoid`, `mempty`, `mconcat`: things you can combine, with an "empty" one
- `Sum`, `Any`: a number that combines by adding, and a `Bool` that combines with "or"
- **Instances that need other instances**: `instance Encode a => Encode [a]`
- `Foldable`, `foldMap`: structures you can walk through
- `Functor`, `fmap`: structures whose contents you can change
- `Word8`, `Word16`, `fromIntegral`: bytes, and converting between number types

## Exercises

1. **Your First Instance:** compare versions, and get sorting for free
2. **Combine Two:** track a minimum and maximum, starting from nothing
3. **Instances from Instances:** turn nested data into bytes
4. **Decode What You Ask For:** the type you want picks the decoder
5. **Fold the Tree:** one function that gives you fifteen
6. **Map the Tree:** what `fmap` promises, and a tree that can't keep the promise
7. **Many Answers, One Pass:** combine a count, a total and a range
8. **Render:** print programs with only the parentheses they need
9. **Numbers or Ranges:** one evaluator, two kinds of answer
10. **Unknowns:** run a program without knowing its inputs

## When you're done

You can read a class as a promise and an instance as the proof. You reach for a `Monoid` when
you see things being accumulated. And you've done symbolic execution, on programs without
branches. Aspect 07 adds the branches.

## Where to go deeper

- "How to make ad-hoc polymorphism less ad hoc" (Wadler and Blott, 1989): the paper that
  introduced type classes
- *Programming in Haskell* (Hutton), chapters 3, 8 and 14
- SICP 2.5.1, "Generic Arithmetic Operations"
