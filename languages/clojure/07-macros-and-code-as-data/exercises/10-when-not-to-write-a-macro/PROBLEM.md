# Exercise 10: When Not to Write a Macro

## What you're learning

If a function can do the job, don't write a macro. This exercise is about what you'd lose.

## The problem

The starter has a macro that passes a value through some functions, one after the other. It works, as
long as you're careful.

**(a)** Write `apply-transforms`, the simplest *function* that does the same.

**(b)** Find arguments for which your function is right and the macro isn't, and put them into
`failing-args`, as quoted data. For example, `'(1 [inc inc])` isn't an answer, because both give 3. The
macro is wrong if it throws, and also if it gives something else.

**(c)** In a comment, explain in two sentences why the macro is the wrong tool here. No test checks
this part.

## The interface

```clojure
(defn apply-transforms [val transforms])   ;; (apply-transforms 1 [inc -]) is -2
(def failing-args)                         ;; '(value transforms)
```

## Run the tests

```bash
clojure -M:test -n clojure-course.macros-and-code-as-data.ex-10-when-not-to-write-a-macro-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/macros_and_code_as_data/ex_10_when_not_to_write_a_macro.clj`.
