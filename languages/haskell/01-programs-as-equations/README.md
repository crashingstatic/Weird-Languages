# Aspect 01: Programs as Equations

## What this teaches

A definition is an equation. You can replace a call with its body, on paper, and always
get the right answer. You'll write functions as sets of equations, replace loops with
recursion and then with `foldr`, and use a function's type to work out what its code can
be.

## Why it matters

You're used to reading code by running it in your head, one step at a time, keeping track
of what each variable holds by now. Equations don't need that. You can read one line
without knowing what ran before it, because nothing did.

Types do more work here too. In exercise 07 you'll write six functions with no
description at all, only their types.

## SICP mapping

Chapters 1.1–1.3: expressions, the substitution model, recursion and higher-order
functions. In SICP, substitution is a model that stops working once assignment arrives in
chapter 3. In Haskell it never stops working.

## Prerequisites

None. This is the starting point.

## Vocabulary introduced

- **Type signature** (`::`): what a function takes and gives back
- **Blank** (`_`), also called a typed hole: a gap that GHC describes for you
- **Guard** (`|`) and **pattern**: choosing an equation by condition or by shape
- `where`: names used only inside one definition
- **Partial application**: giving a function some of its arguments
- `.`: joining two functions
- `map`, `filter`, `foldr`
- **Type variable** (`a`, `b`): stands for any type
- **Constraint** (`Eq a =>`): what a type variable must be able to do
- `Maybe`, `case`: a value that might not be there, and how to check

## Exercises

1. **First Equations:** fill two blanks, and learn to read GHC's messages
2. **Guards and Patterns:** finish `clamp` and `fizzBuzz`
3. **Walk a List:** count items without a loop
4. **Partial Application:** `between`, `applyTwice` and a text pipeline
5. **Your Own map and filter:** write both from scratch
6. **The Pattern Behind the Pattern:** write `foldr`, then redo exercises 03 and 05 with it
7. **One Possible Answer:** implement six functions from their types alone
8. **Run-Length Encoding:** `encode` and `decode`, and a law that connects them
9. **Maybe Instead of Null:** four functions that might have no answer
10. **A Store:** named values, and the first piece of the capstone

## When you're done

You can read a Haskell type and say what the function could do. You can write a recursive
function without thinking about a call stack, and you know when `foldr` already does the
job. You've also written code that can't forget to check for a missing value.

Two pieces come back later. Aspect 06 flattens the nested `case` from exercise 09, and the
store from exercise 10 is used in aspects 02, 04 and 07 and in the capstone.

## Where to go deeper

- [SICP 1.1.5](https://mitp-content-server.mit.edu/books/content/sectbyfn/books_pres_0/6515/sicp.zip/full-text/book/book-Z-H-10.html#%_sec_1.1.5),
  "The Substitution Model for Procedure Application"
- *Programming in Haskell* (Hutton), chapters 1–7
- "Theorems for free!" (Wadler, 1989): why exercise 07 works, and how far it goes
