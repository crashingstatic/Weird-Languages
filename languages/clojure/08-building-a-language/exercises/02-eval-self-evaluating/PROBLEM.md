# Exercise 02: Eval Self-Evaluating

## What you're learning

Evaluating starts with the values that mean themselves.

## The problem

Which values are equal to what they evaluate to? Ask Clojure: try `(= x (eval x))` for a number, a
string, `true`, `nil`, a symbol and a list. Tiny answers the same for these.

Fill in `self-evaluating?`, which gives `true` or `false`, and the blank in `tiny-eval`.

## The interface

```clojure
(self-evaluating? exp)   ;; true or false
(tiny-eval exp)          ;; throws if it can't
```

## Run the tests

```bash
clojure -M:test -n clojure-course.building-a-language.ex-02-eval-self-evaluating-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/building_a_language/ex_02_eval_self_evaluating.clj`.
