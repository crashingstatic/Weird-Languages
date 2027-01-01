# Exercise 07: tree-sum

## What you're learning

Not every recursion can be converted to a `loop` with an accumulator. In this one, a function
calls itself several times per step. Before you write it, try to say what the
accumulator would be, and what you'd `recur` with.

## The problem

Implement `tree-sum`: given a nested vector structure where every leaf is a
number, return the sum of all leaves. The nesting depth is arbitrary.

For example:
- `(tree-sum [1 2 3])` → `6`
- `(tree-sum [1 [2 [3]] 4])` → `10`
- `(tree-sum [])` → `0`

A "leaf" is anything that is a number (satisfies `number?`). A "branch" is
anything that is sequential (satisfies `sequential?`).

## The interface

```clojure
(defn tree-sum [tree])  ;; returns the sum of all numeric leaves
```

## Constraints

- Use plain recursion, not `loop`/`recur`. Exercise 08 comes back to that.

## Run the tests

```bash
clojure -M:test -n clojure-course.recursion-and-recur.ex-07-tree-sum-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/recursion_and_recur/ex_07_tree_sum.clj`.
