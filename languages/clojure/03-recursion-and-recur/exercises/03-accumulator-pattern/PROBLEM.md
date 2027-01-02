# Exercise 03: The Accumulator Pattern

## What you're learning

The accumulator pattern: a computation that builds its result on the
way *back up* the call stack (linear-recursive) becomes one that carries the
partial result *forward* through an accumulator (linear-iterative). Often that's the price
you pay for `recur`. Here the accumulator makes it easier.

## The problem

Implement `digits->number`: given a sequence of digits, return the number that they spell.
`(digits->number [4 0 2])` is `402`.

A recursive version would have to know how much the `4` is worth, and that depends on how many
digits follow. Yours doesn't need to know.

## The interface

```clojure
(defn digits->number [digits])  ;; returns a number; 0 for no digits
```

## Hints

- You've read `4`. What do you have? Now you read `0`. What do you have?
- Search for: Horner's method.

## Run the tests

```bash
clojure -M:test -n clojure-course.recursion-and-recur.ex-03-accumulator-pattern-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/recursion_and_recur/ex_03_accumulator_pattern.clj`.
