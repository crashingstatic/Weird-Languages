# Aspect 03: Compute Only What's Needed

## What this teaches

Writing down a value and computing it are two separate events. So you can define something
endless, and let whoever uses it decide how much of it exists. You'll define lists with
themselves, separate a loop from its stopping rule, fill a table without choosing an order,
and search trees that never end.

## Why it matters

This is the biggest step away from every language you know. In Clojure, some sequences were
lazy. Here, everything is. That separates *what the possibilities are* from *how far we
look*. Most loops mix the two, because building the possibilities would mean computing all
of them.

It isn't free. Work that hasn't been done yet takes memory, and exercise 07 shows a program
where that goes wrong.

## SICP mapping

Chapters 3.5 (streams) and 4.2 (lazy evaluation). SICP adds streams as a special kind of
list, and later rewrites the evaluator to make everything lazy. Haskell starts there.

## Prerequisites

Aspects 01 and 02.

## Vocabulary introduced

- **Laziness**: a value is computed when something first needs it
- **Thunk**: a piece of work that hasn't been done yet
- `undefined`: crashes if anything computes it
- `iterate`, `takeWhile`, `zipWith`: making and combining endless lists
- **List comprehension**: `[f x | x <- list]`, like `for`
- `Integer`: a whole number with no size limit
- `listArray`, `!`: arrays whose cells are computed when they're read
- `Map`: like Clojure's maps, with one type for the keys and one for the values
- **Strictness** and **bang patterns** (`!x`): computing something now
- `foldl'`: what Clojure calls `reduce`

## Exercises

1. **Endless Lists:** define lists that never end, and use part of them
2. **A List Made from Itself:** Fibonacci numbers and running totals
3. **What Gets Computed:** why you can write your own `if`
4. **Hamming's Problem:** say what the numbers are, not how to find them
5. **Generate, Then Stop:** one stopping rule for two unrelated problems
6. **Edit Distance:** dynamic programming with no order to get wrong
7. **When Laziness Hurts:** fix two functions that pile up work
8. **A Spreadsheet:** formulas that read each other, in any order
9. **A Tree of Choices:** search a tree that never ends
10. **Bisect:** find a number among billions by asking about whole ranges

## When you're done

You can separate generating from choosing, and you'll notice loops in your other languages
that mix them. You know what a thunk is, and when to add a bang.

The tree from exercise 09 and the intervals from exercise 10 come back in the capstone,
where they hold the paths through a program and the inputs that might crash it.

## Where to go deeper

- "Why Functional Programming Matters" (John Hughes, 1990): the paper behind exercise 05,
  and still the best case for laziness
- SICP 3.5.3, "Exploiting the Stream Paradigm"
- *Programming in Haskell* (Hutton), chapter 15
