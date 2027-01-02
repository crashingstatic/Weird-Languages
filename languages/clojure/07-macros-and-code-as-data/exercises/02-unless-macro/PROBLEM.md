# Exercise 02: Unless Macro

## What you're learning

A macro gets code and gives back code. That happens before the program runs.

## The problem

`unless` is `if` with its two answers swapped. Only the chosen one may be evaluated.

Before you fill in the macro, write it as a *function* and call
`(unless-fn true (println "boom") :fine)`. What does it print, and why can't any function do better?

## The interface

```clojure
(unless condition then else)   ;; then, if the condition is false or nil

(unless false :then :else)     ;=> :then
(unless 42 :then :else)        ;=> :else
```

## Run the tests

```bash
clojure -M:test -n clojure-course.macros-and-code-as-data.ex-02-unless-macro-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/macros_and_code_as_data/ex_02_unless_macro.clj`.
