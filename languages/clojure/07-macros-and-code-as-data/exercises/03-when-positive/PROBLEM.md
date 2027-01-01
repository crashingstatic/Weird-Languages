# Exercise 03: When Positive

## What you're learning

A macro can do something that no function can: introduce a name for the caller's code.

## The problem

`(when-positive [name expression] body...)` computes the expression, gives the value that name, and runs
the body if it's positive. The answer is the last value of the body. If the value isn't positive, the
answer is `nil`, and the body doesn't run.

The expression may be slow, or take something from a queue. So it runs once.

## The interface

```clojure
(when-positive [n (- 7 2)]
  (println n "left")
  (* n 10))                 ;=> 50

(when-positive [n (- 2 7)]
  (* n 10))                 ;=> nil
```

## Hints

- `(macroexpand-1 '(when-positive [n 5] n))` shows what you've built.

## Run the tests

```bash
clojure -M:test -n clojure-course.macros-and-code-as-data.ex-03-when-positive-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/macros_and_code_as_data/ex_03_when_positive.clj`.
