# Exercise 01: Quote and Unquote

## What you're learning

Code is a list. A template builds one, with some parts filled in.

## The problem

Each of these functions gives back code as data. Nothing in it is run.

1. `quoted-symbol` gives the symbol `hello`.
2. `make-inc-form` gets a value and gives the code that adds 1 to it.
3. `make-sum-form` gets a list of values and gives the code that adds them all up.
4. `make-let-form` gets a symbol, a value and a body, and gives a `let` that binds the symbol to the
   value around that body.

## The interface

```clojure
(quoted-symbol)                     ;=> hello, the symbol
(make-inc-form 5)                   ;=> (clojure.core/inc 5)
(make-sum-form [1 2 3])             ;=> (clojure.core/+ 1 2 3)
(make-let-form 'x 5 '(inc x))       ;=> (clojure.core/let [x 5] (inc x))
```

## Hints

With `x` bound to 5 and `xs` to `[1 2]`:

```clojure
'a          ;=> a
`(a ~x)     ;=> (user/a 5)
`(a ~xs)    ;=> (user/a [1 2])
`(a ~@xs)   ;=> (user/a 1 2)
```

## Run the tests

```bash
clojure -M:test -n clojure-course.macros-and-code-as-data.ex-01-quote-and-unquote-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/macros_and_code_as_data/ex_01_quote_and_unquote.clj`.
