# Exercise 07: Cond Thread

## What you're learning

Clojure's `cond->` passes a value through the steps whose test is true. What does your macro's expansion
look like with many steps?

## The problem

Write `my-cond->` without `cond->`. It gets a value, and then pairs of a test and a form. If the test is
true, the value goes through the form as its second element, like in `->`. If not, the form is skipped.
The next pair goes on with what came out.

Each test and each form runs at most once.

## The interface

```clojure
(my-cond-> value test form test form ...)

(my-cond-> 1
  true  (+ 1)    ;; applied: 2
  false (* 100)  ;; skipped: still 2
  true  (+ 1))   ;; applied: 3
;=> 3
```

## Hints

- `(partition 2 clauses)` groups pairs.
- `(clojure.walk/macroexpand-all '(my-cond-> 1 a inc b inc c inc))` shows the code that you've made. Count
  how often each step occurs in it.

## Run the tests

```bash
clojure -M:test -n clojure-course.macros-and-code-as-data.ex-07-cond-thread-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/macros_and_code_as_data/ex_07_cond_thread.clj`.
