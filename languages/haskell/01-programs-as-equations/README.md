# Aspect 01: Programs as Equations

## What this teaches

A definition is an equation. You can replace a call with its body, on paper, and always get
the right answer. You've written functions without loops and assignment before, in Clojure.
What's new is the form: equations with patterns, functions that take one argument at a
time, and types that say what a function's code can be.

## Why it matters

In C, you read code by running it in your head, one step at a time. Clojure made change
rare and easy to see, but you still had to know what an atom held *by now*. In a Haskell
function there's nothing to keep track of. You can read one line without knowing what ran
before it, because nothing did.

Clojure had no types. Here they do a lot of the work: in exercise 07 you'll write six
functions with no description at all, only their types.

## SICP mapping

Chapters 1.1–1.3: expressions, the substitution model, recursion and higher-order
functions. In SICP, substitution is a model that stops working once assignment arrives in
chapter 3. In Haskell it never stops working.

## Prerequisites

The Clojure module.

## Vocabulary introduced

- **Type signature** (`::`): what a function takes and gives back
- **Blank** (`_`), also called a typed hole: a gap that GHC describes for you
- **Guard** (`|`): like `cond`
- **Pattern**: destructuring that can also fail to fit
- `where`: like `let`, but written after the code that uses it
- **Partial application**: giving a function some of its arguments. You don't need `partial`
- `.`: `comp`
- `zipWith`: `map` for two lists
- `foldr`: looks like `reduce`, and isn't
- **Type variable** (`a`, `b`): stands for any type
- **Constraint** (`Eq a =>`): what a type variable must be able to do
- `Maybe`, `case`: a value that might not be there, and how to check

## Exercises

1. **First Equations:** fill in the blanks, and learn to read GHC's messages
2. **Guards and Patterns:** finish `clamp` and `fizzBuzz`
3. **Walk a List:** look two items ahead in a list
4. **Partial Application:** `between`, a text pipeline, and a function applied to itself
5. **Your Own map and filter:** write both as equations, and the one for two lists
6. **The Pattern Behind the Pattern:** write `foldr`, and find out why it isn't `reduce`
7. **One Possible Answer:** implement six functions from their types alone
8. **Run-Length Encoding:** `encode` and `decode`, and a law that connects them
9. **Maybe Instead of Null:** four functions that might have no answer
10. **A Store:** named values, and the first piece of the capstone

## When you're done

You can read a Haskell type and say what the function could do. You can write a recursive
function without `recur` or an accumulator, and you know when `foldr` already does the job.
You've also written code that can't forget to check for a missing value.

Two pieces come back later. Aspect 06 flattens the nested `case` from exercise 09, and the
store from exercise 10 is used in aspects 02, 04 and 07 and in the capstone.

## Where to go deeper

- [SICP 1.1.5](https://mitp-content-server.mit.edu/books/content/sectbyfn/books_pres_0/6515/sicp.zip/full-text/book/book-Z-H-10.html#%_sec_1.1.5),
  "The Substitution Model for Procedure Application"
- *Programming in Haskell* (Hutton), chapters 1–7
- "Theorems for free!" (Wadler, 1989): why exercise 07 works, and how far it goes
