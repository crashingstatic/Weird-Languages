# Exercise 09: Interval Arithmetic

## What you're learning

SICP's interval arithmetic system (Section 2.1.4): if you only know that a number is between
2 and 3, and another one between 4 and 5, what do you know about their product? You write
the same few functions as for rational numbers. Two of them are harder than they look.

## The problem

Implement an interval arithmetic package:

- `make-interval`: constructs an interval from a lower and upper bound.
- `lower-bound`: returns the lower bound.
- `upper-bound`: returns the upper bound.
- `contains-zero?`: returns true if zero is in the interval. The bounds belong to it.
- `width`: returns half the distance between the bounds.
- `add-interval`, `mul-interval`, `div-interval`: return the smallest interval that holds
  every result you can get from one number in the first interval and one in the second.

Before you write `mul-interval`, work out `[-2, 3]` times `[-4, 5]` on paper.

One of the three operations can't always give an interval. Then it must throw an exception:
`(throw (ex-info "message" {}))`.

## The interface

```clojure
(defn make-interval [lo hi])
(defn lower-bound [i])
(defn upper-bound [i])
(defn contains-zero? [i])
(defn width [i])
(defn add-interval [a b])
(defn mul-interval [a b])
(defn div-interval [a b])
```

## Run the tests

```bash
clojure -M:test -n clojure-course.data-and-abstraction.ex-09-interval-arithmetic-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/data_and_abstraction/ex_09_interval_arithmetic.clj`.
