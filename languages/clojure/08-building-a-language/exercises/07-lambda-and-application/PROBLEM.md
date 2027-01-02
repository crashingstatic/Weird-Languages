# Exercise 07: Lambda and Application

## What you're learning

`lambda` makes a procedure. After this exercise, you have a working language.

## The problem

**(a)** `make-procedure` gives a map with `:type :compound`, `:params`, `:body`, and whatever else a call
will need. The body is a vector of expressions.

**(b)** `tiny-apply` calls a procedure. A primitive is a Clojure function, as in exercise 06. For a
compound one, run the body with the parameters bound to the arguments. `eval-sequence` runs several
expressions. Calling anything else is an error.

`tiny-apply` gets a procedure and arguments, but no environment. So which one does the body run in?

`tiny-eval` is given. It calls your functions for `lambda`, for calls, and for
`(define (f x) body)`, which is short for `(define f (lambda (x) body))`.

## The interface

```clojure
(make-procedure params body env)   ;; (make-procedure ["x"] ['(+ x 1)] env)
(tiny-apply proc args)             ;; with that procedure and [5], it gives 6
```

## Run the tests

```bash
clojure -M:test -n clojure-course.building-a-language.ex-07-lambda-and-application-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/building_a_language/ex_07_lambda_and_application.clj`.
