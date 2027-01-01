# Exercise 02: Let Binding

## What you're learning

`let` gives names to values inside one expression:

```clojure
(let [pi        3.14159
      base-area (* pi 2 2)]
  (* base-area 10))
```

The names exist only inside the `let`, and the value of its last line is the value of the
whole. Each name can use the ones above it. It looks like a list of assignments. It isn't
one, and that's what this exercise is about.

## The problem

**1. Hours, minutes, seconds.** `hms` splits a number of seconds: `(hms 3661)` is
`[1 1 1]`, one hour, one minute and one second. In C you might write:

```c
int h = t / 3600;  t %= 3600;
int m = t / 60;    t %= 60;
int s = t;
```

Here, nothing can change `t`. Fill in the three values.

**2. Two names, or one?** `(fn [] x)` is a function without arguments that returns `x`.
What's the value of this expression? Write it down before you try it.

```clojure
(let [x 1
      f (fn [] x)
      x 2]
  (f))
```

## The interface

```clojure
(defn hms [t] ...)        ;; returns a vector [hours minutes seconds]
(def what-f-returns ___)  ;; the value of the expression
```

`[h m s]` in the starter makes a vector of three values. Aspect 04 is about vectors and
maps.

## Hints

- Search for: clojure quot, rem.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.functional-foundations.ex-02-let-binding-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/functional_foundations/ex_02_let_binding.clj`.
