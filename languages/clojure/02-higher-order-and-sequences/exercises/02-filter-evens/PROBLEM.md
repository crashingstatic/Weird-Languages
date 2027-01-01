# Exercise 02: Filter Evens

## What you're learning

`filter` takes a predicate and a collection and returns a sequence of elements
for which the predicate returns true. It's how you express "keep only the
elements that satisfy this condition" — the functional replacement for an
`if` inside a `for` loop. To be exact, the predicate only has to return something that
*counts* as true.

## The problem

Fill in the blanks of two functions:

- `(evens-only xs)` returns the even numbers from `xs`.
- `(truthy-only xs)` returns the elements of `xs` that an `if` would take for true. The
  blank is one function that comes with Clojure, and it isn't a predicate.

Before you run the test, decide which of these six are left: `0`, `nil`, `""`, `false`,
`[]` and `:no`. C, Python and JavaScript don't agree about them, and Clojure has its own
answer.

Use the built-in `filter`.

## The interface

```clojure
(defn evens-only [xs] ...)   ;; returns a seq of even numbers
(defn truthy-only [xs] ...)  ;; returns a seq without the elements that count as false
```

## Hints

- `filter` takes a predicate and a collection: `(filter pred coll)`. `neg?` and `zero?`
  from aspect 01 are predicates, and there are many more.
- Search for: clojure truthiness.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.higher-order-seqs.ex-02-filter-evens-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/higher_order_seqs/ex_02_filter_evens.clj`.
