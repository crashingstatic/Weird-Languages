# Exercise 01: Multimethod Shape Area

## What you're learning

A **multimethod** is a function with many implementations. `defmulti` says what to look at, and each
`defmethod` says what to do when it finds a certain value. Anybody can add a method later, from any
file.

## The problem

Two methods of `area` are there, for circles and rectangles. But nobody has told `area` how to choose
between them.

1. Fill that in.
2. Add `:triangle`, with `:base` and `:height`. Its area is half of base times height.

## The interface

```clojure
(area {:shape :circle :radius 1})             ;=> 3.141592653589793
(area {:shape :triangle :base 3 :height 4})   ;=> 6.0
```

## Hints

- `defmulti` wants a function that's called with the same arguments as `area`. Which function turns
  `{:shape :circle :radius 1}` into `:circle`? You've used it since aspect 04.
- In the REPL, a second `defmulti` with the same name does nothing. After a change, run
  `(ns-unmap *ns* 'area)` first, and then load the file again.

## Run the tests

```bash
clojure -M:test -n clojure-course.polymorphism-and-protocols.ex-01-multimethod-shape-area-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/polymorphism_and_protocols/ex_01_multimethod_shape_area.clj`.
