# Exercise 10: Tiny REPL

## What you're learning

People don't type one whole expression on each line. A REPL has to notice when one is complete.

## The problem

`run-session` gets the lines that somebody types, one after the other. After each line, a REPL shows the
values of the expressions that are now complete. That can be none, if the line stops in the middle of
one, or several. All lines share one environment. A string never spans two lines.

Give a vector for each line, with what's shown. A mistake in the program, such as a name that isn't
bound, is still an error.

The parser and the evaluator are given. What does the parser do with half an expression?

## The interface

```clojure
(run-session ["(+ 1 2) (+ 3 4)"])              ;=> [[3 7]]
(run-session ["(define x 10)" "(+ x" "5)"])    ;=> [[10] [] [15]]
```

## Run the tests

```bash
clojure -M:test -n clojure-course.building-a-language.ex-10-tiny-repl-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/building_a_language/ex_10_tiny_repl.clj`.
