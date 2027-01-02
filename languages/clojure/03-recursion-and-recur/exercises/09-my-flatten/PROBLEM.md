# Exercise 09: my-flatten

## What you're learning

Back to the plain recursion of exercise 07. It gave you a number for each branch, and numbers
are easy to add. This time, each branch gives you a sequence.

## The problem

Implement `my-flatten`: given an arbitrarily nested structure, return a flat
sequence of all non-sequential leaves, preserving left-to-right order.

For example:
- `(my-flatten [1 [2 [3]] 4])` → `(1 2 3 4)`
- `(my-flatten [])` → `()`
- `(my-flatten [[[]]])` → `()`

Do not use `clojure.core/flatten`.

## The interface

```clojure
(defn my-flatten [coll])  ;; returns a flat sequence of all leaves
```

## Constraints

- Must not use `clojure.core/flatten`.

## Run the tests

```bash
clojure -M:test -n clojure-course.recursion-and-recur.ex-09-my-flatten-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/recursion_and_recur/ex_09_my_flatten.clj`.
