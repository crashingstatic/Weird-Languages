# Exercise 03: Destructuring Arguments

## What you're learning

Destructuring lets you bind names to parts of a data structure directly in a
function's argument list. Associative destructuring pulls values out of maps;
sequential destructuring pulls values out of vectors. This eliminates the
repetitive `(:key m)` calls you'd otherwise write.

## The problem

The bodies of two functions are finished, and use names that nobody has defined. Change
only the argument lists:

1. `full-name` takes a person map and returns `"<first> <last>"`.
2. `midpoint` takes one line segment, `{:from [0 0] :to [2 4]}`, and returns the point in the
   middle as a vector. It needs four names, and has one argument.

## The interface

```clojure
(defn full-name [person])   ;; person has :first and :last keys
(defn midpoint [segment])   ;; segment has :from and :to, both [x y]; returns [mx my]
```

## Hints

- `(defn f [[a b]] ...)` takes one vector, and `a` and `b` are its elements.
- `(defn f [{:keys [a b]}] ...)` takes one map, and `a` and `b` are the values under `:a` and
  `:b`.
- Search for: clojure nested destructuring.

## Run the tests

```bash
clojure -M:test -n clojure-course.data-and-abstraction.ex-03-destructure-args-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/data_and_abstraction/ex_03_destructure_args.clj`.
