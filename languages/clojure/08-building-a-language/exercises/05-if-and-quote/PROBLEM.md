# Exercise 05: If and Quote

## What you're learning

Some forms have rules of their own. They're called **special forms**.

## The problem

Write the two functions that `tiny-eval` calls for them:

**(a)** `eval-quote` gets `(quote datum)`.

**(b)** `eval-if` gets `(if test then else)`, where `else` may be missing.

Both work as in Clojure. Could `if` be an ordinary procedure, whose arguments are evaluated before the
call? One test has an answer to that.

The environment and the rest of `tiny-eval` are given.

## The interface

```clojure
(eval-quote exp env)                      ;; exp is the whole form
(eval-if exp env)

(tiny-eval '(quote (a b)) (list (atom {})))    ;=> (a b)
(tiny-eval '(if false 1) (list (atom {})))     ;=> nil
```

## Run the tests

```bash
clojure -M:test -n clojure-course.building-a-language.ex-05-if-and-quote-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/building_a_language/ex_05_if_and_quote.clj`.
