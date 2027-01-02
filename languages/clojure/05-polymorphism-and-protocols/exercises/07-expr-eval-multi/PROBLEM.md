# Exercise 07: Expression Evaluator via Multimethods

## What you're learning

A formula can be plain data, and a program can look at it in more than one way: compute it, or print it.

## The problem

Expressions are maps with an `:op` key:

```clojure
{:op :number :value 5}
{:op :sum :left expr :right expr}
{:op :product :left expr :right expr}
```

Implement two multimethods:

1. `eval-expr` gives the number that the expression stands for.
2. `stringify` gives a string like `"((5 + 3) * 2)"`. Each sum and each product gets its parentheses,
   also the outermost one.

The test adds an `:op` of its own, `:negate`, from its own file.

## The interface

```clojure
(defmulti eval-expr :op)
(defmulti stringify :op)

(eval-expr {:op :number :value 5})    ;=> 5
(stringify {:op :number :value 5})    ;=> "5"
```

## Run the tests

```bash
clojure -M:test -n clojure-course.polymorphism-and-protocols.ex-07-expr-eval-multi-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/polymorphism_and_protocols/ex_07_expr_eval_multi.clj`.
