# Exercise 04: When-Not from Scratch

## What you're learning

How little can a macro do? Most of the time, the work fits in a function, and only one small thing is
left over.

## The problem

1. `when-not-fn` is an ordinary function. It gets a condition and a function without arguments. If the
   condition is false or `nil`, it calls the function and gives its answer. Otherwise it gives `nil`.
2. `my-when-not` is the macro. It doesn't decide anything: there's no `if`, `when` or `cond` in its
   expansion. It calls `when-not-fn`, and the body still doesn't run when it shouldn't.

The test swaps `when-not-fn` for another function, to see whether your macro uses it.

## The interface

```clojure
(defn when-not-fn [condition f])
(my-when-not condition body...)      ;; the macro

(when-not-fn false (fn [] :yes))     ;=> :yes
(my-when-not (> 1 2) :a :b)          ;=> :b
```

## Run the tests

```bash
clojure -M:test -n clojure-course.macros-and-code-as-data.ex-04-when-not-from-scratch-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/macros_and_code_as_data/ex_04_when_not_from_scratch.clj`.
