# Exercise 06: my-nth

## What you're learning

Until now, you went through every element. This time you have to stop at the right moment,
and there are two of them.

## The problem

Implement `my-nth`: given a sequence `xs` and a zero-based index `n`, return
the element at that position. If `n` is negative or beyond the end of the
sequence, throw an `IndexOutOfBoundsException`.

The sequence may never end. `(range)` is all the numbers from 0 on, and
`(my-nth (range) 1000)` is `1000`.

To throw: `(throw (IndexOutOfBoundsException. "some message"))`.

## The interface

```clojure
(defn my-nth [xs n])  ;; returns the element at index n, or throws
```

## Constraints

- Must use `loop`/`recur`.
- Must not use `nth`.
- Must throw `IndexOutOfBoundsException` on out-of-bounds access.

## Run the tests

```bash
clojure -M:test -n clojure-course.recursion-and-recur.ex-06-my-nth-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/recursion_and_recur/ex_06_my_nth.clj`.
