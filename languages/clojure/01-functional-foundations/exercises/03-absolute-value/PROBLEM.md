# Exercise 03: Absolute Value

## What you're learning

In Clojure, `if` is an expression, not a statement. It evaluates to a value —
the "then" branch if the condition is truthy, the "else" branch otherwise.
There is no ternary operator because `if` already is one. An expression can stand
anywhere where a value can, and here that goes further than in C.

## The problem

`sign` is finished, and shows you `cond`. Implement the other three:

- `my-abs` — returns the absolute value of `n`.
- `plus-abs` — returns `a + |b|`. The starter has `(___ a b)`, and nothing around it
  may change. So the blank is in the place where the function goes. Don't work out `|b|`.
- `clamp` — limits `n` to the range from `lo` to `hi`. For the range from 0 to 10,
  `-3` becomes `0`, `15` becomes `10`, and `5` stays. Write it as one expression,
  without `if` or `cond`.

## The interface

```clojure
(defn sign [n] ...)        ;; finished: returns -1, 0, or 1
(defn my-abs [n] ...)      ;; returns |n|
(defn plus-abs [a b] ...)  ;; returns a + |b|
(defn clamp [n lo hi] ...) ;; returns n, limited to [lo, hi]
```

## Hints

- `if` syntax: `(if condition then-expr else-expr)`.
- `neg?`, `pos?`, and `zero?` are built-in predicates.
- Search for: clojure min, max.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.functional-foundations.ex-03-absolute-value-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/functional_foundations/ex_03_absolute_value.clj`.
