# Exercise 06: Power (Recursive)

## What you're learning

Simple recursion: a function that calls itself with a smaller problem until
it hits a base case. This is the most direct way to express "do something
n times" in a functional language — no loop variable, no mutation, just a
function and a shrinking argument.

## The problem

Implement `(power b n)`, which returns `b` raised to the power `n`. `n` is any integer,
so it can be negative too:

- `(power 2 10)` is `1024`.
- `(power 2 -3)` is `1/8`.
- `(power 0 0)` is `1`. You don't need to decide what `(power 0 -1)` is.

Use recursion, and don't use `Math/pow`.

## The interface

```clojure
(defn power [b n] ...)  ;; returns b^n for any integer n
```

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.functional-foundations.ex-06-power-recursive-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/functional_foundations/ex_06_power_recursive.clj`.
