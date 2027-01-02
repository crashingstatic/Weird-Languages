# Exercise 02: An Alternating Sum

## What you're learning

In exercise 01, you could change the order of the multiplications, and nobody noticed. This
time it matters.

## The problem

`alternating-sum` puts a minus between the numbers, and the brackets to the right:

- `(alternating-sum [9 4])` is `9 - 4`, which is `5`.
- `(alternating-sum [9 4 1])` is `9 - (4 - 1)`, which is `6`.
- `(alternating-sum [])` is `0`.

The recursive version in the starter says exactly that. Turn it into a `loop`.

The move that worked for `factorial` would be to start with 0, and to make `(- x acc)` the
next `acc` for each element `x`. That's right for some lists, and wrong for others. Which
ones?

## The interface

```clojure
(defn alternating-sum [xs])  ;; returns x1 - (x2 - (x3 - ...))
```

## Hints

- Write `9 - (4 - (1 - 7))` without brackets.

## Run the tests

```bash
clojure -M:test -n clojure-course.recursion-and-recur.ex-02-tail-recur-sum-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/recursion_and_recur/ex_02_tail_recur_sum.clj`.
