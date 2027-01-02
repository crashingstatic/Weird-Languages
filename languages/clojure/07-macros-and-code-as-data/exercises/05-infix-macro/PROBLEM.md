# Exercise 05: Infix Macro

## What you're learning

A macro can give a few lines of your program a syntax of their own.

## The problem

`infix` turns ordinary arithmetic into Clojure, with the usual rules: `*` and `/` first, then `+` and
`-`, then `=`, `<`, `>`, `<=` and `>=`. On the same level, it goes from left to right.

Between two operators there's always one Clojure expression, such as `7`, `x` or `(count xs)`.

Where does the work belong: in the macro, or in an ordinary function that turns one list into another?

## The interface

```clojure
(infix 1 + 2)               ;=> 3
(infix 1 + 2 * 3)           ;=> 7
(infix 10 - 3 - 2)          ;=> 5
(infix 2 * 3 + 4 * 5 = 26)  ;=> true
```

## Hints

- In `1 + 2 * 3`, which operator is applied *last*?

## Run the tests

```bash
clojure -M:test -n clojure-course.macros-and-code-as-data.ex-05-infix-macro-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/macros_and_code_as_data/ex_05_infix_macro.clj`.
