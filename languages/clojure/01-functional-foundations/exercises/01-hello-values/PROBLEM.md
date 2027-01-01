# Exercise 01: Hello Values

## What you're learning

In Clojure, `def` binds a name to a value in the current namespace. There are
no variable declarations, no type annotations, no assignment operators — just
a name and a value. And everything you can write has a value, so the question is
always the same: what does this evaluate to?

## The problem

First, define two values and a function:

- `pi` — the double `3.14159`
- `greeting` — the string `"Hello, Clojure!"`
- `circle-area` — a function that takes a radius `r` and returns the area of the
  circle

Then be the evaluator. Work out the value of each of these, and write down the
value, not the expression:

| Name | What's its value? |
|------|-------------------|
| `value-1` | `(/ 7 2)` |
| `value-2` | `(< 1 5 3)` |
| `value-3` | `(* 2 (- 10 3 2))` |

Do it before you try them out. Two of the three would surprise a C programmer.

## The interface

```clojure
(def pi ___)
(def greeting ___)
(defn circle-area [r] ...)

(def value-1 ___)
(def value-2 ___)
(def value-3 ___)
```

## Hints

- `def` creates a global binding: `(def name value)`.
- `defn` is shorthand for `def` + `fn`: `(defn name [args] body)`.
- The function comes first, and then its arguments: `(* 3 4)` is `12`.
- You can use `pi` inside `circle-area` — it's already defined in the same namespace.
- Search for: clojure ratio.
- To try an expression, run `clojure -M -e '(* 3 4)'` in a terminal.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.functional-foundations.ex-01-hello-values-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/functional_foundations/ex_01_hello_values.clj`.
