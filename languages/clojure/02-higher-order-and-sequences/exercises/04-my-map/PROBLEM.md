# Exercise 04: My Map

## What you're learning

`map` is not magic. It's a function that you could have written. Building it yourself
makes the abstraction concrete: a higher-order function is just a function
that takes a function.

## The problem

Implement `(my-map f coll)` that behaves like Clojure's built-in `map` for
a single collection: it applies `f` to each element and returns a sequence
of the results.

- `(my-map inc [1 2 3])` => `(2 3 4)`
- `(my-map str [1 2 3])` => `("1" "2" "3")`
- `(my-map inc [])` => `()`

Laziness is **not** required. An eager, fully-realized sequence is fine.
Do not use the built-in `map`, `mapv`, or `for`.

## The interface

```clojure
(defn my-map [f coll] ...)  ;; returns a seq of (f elem) for each elem
```

## Hints

- Suppose you already had `(my-map f (rest coll))`. What's missing?
- `(cons 1 [2 3])` is `(1 2 3)`.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.higher-order-seqs.ex-04-my-map-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/higher_order_seqs/ex_04_my_map.clj`.
