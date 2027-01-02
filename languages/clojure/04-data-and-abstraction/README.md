# Aspect 04: Data and Abstraction

## What this teaches

Clojure's approach to data: model the world as immutable maps, vectors, and
sets first; write small functions that transform them; reach for protocols and
records only when plain data isn't enough. The persistent collection literals
are not afterthoughts — they're the substrate everything else builds on.

## Why it matters

A Java programmer reaches for a class. A C programmer reaches for a struct. A
Clojure programmer reaches for a map. This shift — from "what is the noun?" to
"what is the shape of the data?" — is the single biggest day-to-day difference
in how Clojure code is written. Data abstraction barriers (constructors and
selectors that hide representation choices) give you the benefits of
encapsulation without the ceremony of class hierarchies.

You can't change a map, only make a new one from it. You'll need that habit for the rest of
the course: none of the other three languages lets you change a value either.

## SICP mapping

Chapter 2.1–2.2 — Building Abstractions with Data. The rational number
package, data abstraction barriers, and the idea that representation choices
should be hidden behind a small interface.

## Prerequisites

Aspects 01 (Functional Foundations), 02 (Higher-Order Functions), and 03
(Recursion and `recur`).

## Vocabulary introduced

Vectors, maps, sets, keywords as functions, `assoc`, `dissoc`, `update`,
`get`, `get-in`, `assoc-in`, `update-in`, destructuring (positional and
associative), `contains?`, `for`, sets as functions.

## Exercises

1. **person-map** — Define a map, and greet someone whose name you don't know.
2. **assoc-update** — Make new maps from old ones, and move a key.
3. **destructure-args** — Write only the argument lists. The bodies are finished.
4. **point-2d-abstract** — Build a 2D point that isn't a collection.
5. **rational-arithmetic** — SICP rational number package: `make-rat`, `add-rat`, `mul-rat`.
6. **deck-of-cards** — Model a 52-card deck as data, and find out which cards are missing.
7. **nested-update** — Write your own `update-in` for deeply nested maps.
8. **binary-tree-of-data** — Immutable BST as nested maps with insert, contains, and traversal.
9. **interval-arithmetic** — SICP interval arithmetic with add, multiply, and divide.
10. **inventory-system** — Design a data shape and implement store inventory operations.

## When you're done

You can model any domain as plain Clojure data — maps, vectors, sets — and
build abstraction barriers that hide representation choices behind constructors
and selectors. You understand that "data first" is not a slogan; it's a
concrete design technique that eliminates most of the boilerplate you'd write
in a class-based language.

## Where to go deeper

- *Structure and Interpretation of Computer Programs*, Sections 2.1–2.2
- [Clojure Reference — Data Structures](https://clojure.org/reference/data_structures)
- Rich Hickey, "The Value of Values" (talk)
