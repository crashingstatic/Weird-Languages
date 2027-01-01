# Exercise 05: my-length

## What you're learning

In C, a loop can change any variable around it. A `loop` has only the names that you give it,
and every `recur` must say what each of them is next. So you have to decide what's worth
remembering.

## The problem

Implement two functions, with `loop`/`recur`:

- `my-length`: given a sequence, return the number of elements.
- `longest-run`: return the length of the longest run of equal neighbors.
  `(longest-run [1 1 2 2 2 3])` is `3`, and `(longest-run [1 2 1 2])` is `1`.

The tests include an input of 1,000,000 elements. Go through it only once.

## The interface

```clojure
(defn my-length [xs])    ;; returns the number of elements in xs
(defn longest-run [xs])  ;; returns the length of the longest run; 0 for no elements
```

## Constraints

- Must use `loop`/`recur`.
- Must not use `count`, `reduce` or `partition-by`.

## Run the tests

```bash
clojure -M:test -n clojure-course.recursion-and-recur.ex-05-my-length-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/recursion_and_recur/ex_05_my_length.clj`.
