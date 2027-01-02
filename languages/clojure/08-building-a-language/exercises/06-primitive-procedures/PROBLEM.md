# Exercise 06: Primitive Procedures

## What you're learning

A language can't do everything by itself. **Primitive procedures** connect Tiny to the language that it's
written in.

## The problem

A primitive is a map like `{:type :primitive :fn +}`, where `:fn` is a Clojure function.

**(a)** `make-global-env` gives an environment that knows the primitives `+`, `-`, `*`, `/`, `=`, `<`,
`>` and `not` under their names.

**(b)** `apply-primitive` calls a primitive. `tiny-eval` uses it already.

**(c)** Tiny also needs `and`. It works like Clojure's. `(and false (undefined-thing))` is `false`. You
may change any part of the file.

## The interface

```clojure
(make-global-env)
(apply-primitive proc args)   ;; (apply-primitive {:type :primitive :fn +} [1 2]) is 3

(tiny-eval '(+ 1 (* 2 3)) (make-global-env))   ;=> 7
(tiny-eval '(and 1 2) (make-global-env))       ;=> 2
(tiny-eval '(and) (make-global-env))           ;=> true
```

## Run the tests

```bash
clojure -M:test -n clojure-course.building-a-language.ex-06-primitive-procedures-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/building_a_language/ex_06_primitive_procedures.clj`.
