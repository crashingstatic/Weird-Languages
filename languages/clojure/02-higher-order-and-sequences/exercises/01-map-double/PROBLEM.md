# Exercise 01: Map Double

## What you're learning

`map` applies a function to every element of a collection and returns a new
sequence of the results. It's the most common replacement for a `for` loop
that transforms each element. Here you use it for the first time.

## The problem

Fill in the blanks of two functions:

- `(double-all xs)` returns a sequence where every element of `xs` is doubled.
- `(deltas xs)` says how much each element differs from the one before it:
  `(deltas [1 4 9 16])` is `(3 5 7)`.

For `deltas`, you'd write a loop over `xs[i + 1] - xs[i]`. Here there's no `i`.

Use the built-in `map`. Do not use a loop or explicit recursion.

## The interface

```clojure
(defn double-all [xs] ...)  ;; returns a seq of each element doubled
(defn deltas [xs] ...)      ;; returns a seq with one element less than xs
```

## Hints

- `map` takes a function and a collection: `(map f coll)`.
- You can pass a named function like `inc`, or an anonymous function like
  `(fn [x] (+ x 10))`, or its shorthand, `#(+ % 10)`.
- `map` also takes several collections, and calls the function with one element of each:
  `(map * [1 2 3] [10 20 30])` is `(10 40 90)`. It stops at the end of the shortest.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.higher-order-seqs.ex-01-map-double-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/higher_order_seqs/ex_01_map_double.clj`.
