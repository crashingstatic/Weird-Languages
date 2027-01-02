# Exercise 07: Memoize with Atom

## What you're learning

Remembering results is easy with one thread. With many, two of them can ask the same new question at
the same moment.

## The problem

`(memoize-with-atom f)` gives a function that answers like `f`, and remembers the answers. Keep them in
an atom.

- It remembers a result of `nil` too.
- `f` may be slow, or send a bill. So for each question it runs **once**, even if twenty threads ask at
  the same time. All twenty get the answer. (Clojure's own `memoize` doesn't promise that.)
- While `f` works on one question, nobody has to wait with a different one.

## The interface

```clojure
(defn memoize-with-atom [f])    ;; returns a function with the same arguments as f
```

## Hints

- `(fn [& args] ...)` takes any number of arguments, as a list. `(apply f args)` calls `f` with them.
- `swap!` may call your function more than once. Count how often `f` runs if you call it in there.
- Search for: clojure delay.

## Run the tests

```bash
clojure -M:test -n clojure-course.state-identity-concurrency.ex-07-memoize-with-atom-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/state_identity_concurrency/ex_07_memoize_with_atom.clj`.
