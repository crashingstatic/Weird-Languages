# Exercise 09: Closures and Lexical Scope

## What you're learning

Somebody else's evaluator, and a bug report.

## The problem

The evaluator in the starter runs everything you've seen so far: recursion, functions as arguments,
`let*`. Two programs go wrong:

```
(define (make-adder n) (lambda (x) (+ n x)))
((make-adder 5) 3)            ; Unbound variable: n

(define y 100)
(define (get-y) y)
(define (f y) (get-y))
(f 1)                         ; gives 1. It should be 100
```

Two reports, one mistake. Find it and repair it.

When the tests pass: Clojure has this behavior as well, for a special kind of variable, and you used one in
aspect 07. Why was it right there?

## The interface

```clojure
(make-global-env)
(tiny-eval exp env)
```

Nothing else is called from outside.

## Run the tests

```bash
clojure -M:test -n clojure-course.building-a-language.ex-09-closures-and-lexical-scope-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/building_a_language/ex_09_closures_and_lexical_scope.clj`.
