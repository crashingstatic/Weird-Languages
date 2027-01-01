# Exercise 04: 2D Point Abstraction

## What you're learning

Data abstraction barriers: a constructor creates the representation, selectors
access it, and all other code uses only the constructor and selectors. Whoever uses your
points can't tell what they're made of. So what do they have to be made of?

## The problem

Implement a 2D point:

- `make-point`: constructs a point from x and y coordinates.
- `point-x`: returns the x coordinate.
- `point-y`: returns the y coordinate.
- `distance`: returns the Euclidean distance between two points. It uses only the other
  three.

**A point must not be a vector, a map, a list or a set.** Atoms, Java objects and strings
don't count either. What's left?

## The interface

```clojure
(defn make-point [x y])          ;; returns a point
(defn point-x [p])               ;; returns the x coordinate
(defn point-y [p])               ;; returns the y coordinate
(defn distance [p1 p2])          ;; returns Euclidean distance between p1 and p2
```

## Hints

- What else can remember two values? You've known it since 01/02.
- If you're stuck, search for: Church pair.

## Run the tests

```bash
clojure -M:test -n clojure-course.data-and-abstraction.ex-04-point-2d-abstract-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/data_and_abstraction/ex_04_point_2d_abstract.clj`.
