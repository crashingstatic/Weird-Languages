# Exercise 08: count-occurrences

## What you're learning

Exercise 07 left the bookkeeping to the call stack: it remembered which branches weren't
finished. The call stack has a limit. Your memory has a much larger one.

## The problem

Implement `count-occurrences`: given a target value and an arbitrarily nested
structure (vectors within vectors), return the number of times the target
appears as a leaf.

For example:
- `(count-occurrences :a [:a :b [:a :c [:a]]])` → `3`
- `(count-occurrences 1 [])` → `0`
- `(count-occurrences :x [:a :b :c])` → `0`

A "leaf" is anything that is not sequential.

The nesting can be 100,000 levels deep. Your `tree-sum` from exercise 07 would end with a
`StackOverflowError`. This one must not.

## The interface

```clojure
(defn count-occurrences [target coll])  ;; returns the count of target in coll
```

## Constraints

- Don't use `flatten` or `tree-seq`.

## Hints

- Search for: depth-first search with an explicit stack.

## Run the tests

```bash
clojure -M:test -n clojure-course.recursion-and-recur.ex-08-count-occurrences-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/recursion_and_recur/ex_08_count_occurrences.clj`.
