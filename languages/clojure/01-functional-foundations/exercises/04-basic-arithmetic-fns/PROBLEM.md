# Exercise 04: Basic Arithmetic Functions

## What you're learning

`defn` is sugar for `def` + `fn`. A function in Clojure is a value — it can
be bound to a name, passed as an argument, returned from another function.
This exercise has you write small functions from scratch so the mechanics of
`defn` become automatic.

## The problem

Implement four functions:

- `square` — returns the square of `n`.
- `average` — returns the arithmetic mean of `a` and `b`.
- `distance-2d` — returns the Euclidean distance between points
  `(x1, y1)` and `(x2, y2)`. `Math/sqrt` gives you the square root.
- `two-largest-squared` — takes three numbers, and returns the sum of the squares of
  the two largest. `(two-largest-squared 3 1 2)` is `13`.

The last one is exercise 1.3 of SICP. You could compare the numbers until you know which
two to take. Can you do it without ever finding out?

## The interface

```clojure
(defn square [n] ...)
(defn average [a b] ...)
(defn distance-2d [x1 y1 x2 y2] ...)
(defn two-largest-squared [a b c] ...)
```

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.functional-foundations.ex-04-basic-arithmetic-fns-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/functional_foundations/ex_04_basic_arithmetic_fns.clj`.
