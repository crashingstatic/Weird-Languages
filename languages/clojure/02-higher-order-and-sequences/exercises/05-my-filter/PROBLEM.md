# Exercise 05: My Filter

## What you're learning

`reduce` gave you numbers so far. But its result can be anything.

## The problem

Implement `(my-filter pred coll)` that behaves like Clojure's built-in
`filter` for a single collection: it returns a sequence of elements for which
`(pred elem)` is truthy.

- `(my-filter even? [1 2 3 4 5])` => `(2 4)`
- `(my-filter pos? [-1 0 1 2])` => `(1 2)`
- `(my-filter even? [])` => `()`

You could do it with the same steps as `my-map`. Do it with one call to `reduce` instead,
and without calling `my-filter` itself.

Laziness is **not** required. Do not use the built-in `filter`, `filterv`,
`remove`, or `for`. A vector in place of a sequence is fine: `(= [2 4] '(2 4))` is true.

## The interface

```clojure
(defn my-filter [pred coll] ...)  ;; returns a seq of elements satisfying pred
```

## Hints

- Search for: clojure conj. Try it on a vector and on a list.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.higher-order-seqs.ex-05-my-filter-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/higher_order_seqs/ex_05_my_filter.clj`.
