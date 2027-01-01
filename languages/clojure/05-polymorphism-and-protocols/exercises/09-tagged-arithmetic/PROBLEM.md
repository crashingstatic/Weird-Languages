# Exercise 09: Tagged Arithmetic

## What you're learning

SICP 2.4 attaches a type tag to each value, and keeps the implementations in a table. That's all that
`defmulti` is. You'll build it, so there's no `defmulti` here.

## The problem

A tagged value is a value with the name of its type. Write

1. `attach-tag`, `type-tag` and `contents`, which put a tag on a value, and take the two apart again.
2. `install`. It gives back a table that knows one more implementation, for one operation and the tags
   of its arguments, in order.
3. `apply-generic`. It finds the right implementation and calls it with the *contents* of the
   arguments. If there is none, it throws, and the message names the operation and the tags.
4. `arithmetic`, a table that can `:add` integers and rationals in all four combinations. The results are
   tagged, too. An integer plus a rational is a rational.

The contents of a rational are `[numerator denominator]`. You don't have to reduce it. Exercise 10 does.

## The interface

```clojure
(defn attach-tag [tag datum])
(defn type-tag [tagged])
(defn contents [tagged])
(defn install [table op tags f])
(defn apply-generic [table op & args])
(def arithmetic)

(install {} :add [:integer :integer] f)   ;; a table with one implementation. An empty one is {}

(contents (apply-generic arithmetic :add
                         (attach-tag :integer 2)
                         (attach-tag :rational [1 3])))   ;=> [7 3]
```

## Hints

- Search for: SICP data-directed programming.

## Run the tests

```bash
clojure -M:test -n clojure-course.polymorphism-and-protocols.ex-09-tagged-arithmetic-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/polymorphism_and_protocols/ex_09_tagged_arithmetic.clj`.
