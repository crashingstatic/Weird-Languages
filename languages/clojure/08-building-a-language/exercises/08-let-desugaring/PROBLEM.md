# Exercise 08: Let Desugaring

## What you're learning

A language can grow without a bigger evaluator. New syntax is rewritten into what's already there. That's
called **desugaring**, and it's the same as what `defmacro` does.

## The problem

**(a)** `let` in Tiny looks like this. `desugar-let` turns it into the call of a `lambda`:

```
(let ((x 1) (y 2)) (+ x y))
```

**(b)** `let*` is like `let`, but each binding sees the earlier ones. `desugar-let*` turns it into something
that you already have. `(let* () 42)` is 42.

Both take code and give code. They evaluate nothing: `tiny-eval` does that with the result. The body can
have several expressions, as in a `lambda`.

## The interface

```clojure
(desugar-let exp)    ;; a call of a lambda, as data
(desugar-let* exp)   ;; starts with let, unless there are no bindings
```

## Run the tests

```bash
clojure -M:test -n clojure-course.building-a-language.ex-08-let-desugaring-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/building_a_language/ex_08_let_desugaring.clj`.
