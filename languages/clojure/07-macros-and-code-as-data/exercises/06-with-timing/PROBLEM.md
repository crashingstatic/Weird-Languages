# Exercise 06: With Timing

## What you're learning

A template's own names land in the middle of somebody else's code.

## The problem

`with-timing` runs its body and gives back a map: `:result` is the last value of the body, and
`:elapsed-ms` is how long it took.

It has to work wherever it's used, also where the caller has variables called `start` and `result`.

## The interface

```clojure
(with-timing body...)

(with-timing (+ 1 2))   ;=> {:result 3 :elapsed-ms 0.042}
```

## Hints

- `(System/nanoTime)` returns nanoseconds.
- Divide by `1e6` to get milliseconds.
- Search for: clojure auto-gensym.

## Run the tests

```bash
clojure -M:test -n clojure-course.macros-and-code-as-data.ex-06-with-timing-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/macros_and_code_as_data/ex_06_with_timing.clj`.
