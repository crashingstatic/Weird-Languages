# Exercise 04: Shape Protocol

## What you're learning

A protocol can have several methods. `reify` makes a one-off object that implements a protocol, without
naming a type.

## The problem

`Circle` and `Rectangle` are records. Fill in their `area` and `perimeter`.

The other two functions give back a `Shape` that has no record of its own:

- `make-composite` takes shapes and is all of them together. They lie next to each other and don't
  overlap, so their areas and their perimeters add up.
- `scale` takes a shape, and is the same shape with every length multiplied by `factor`.

Both have to work for shapes that somebody else writes next year. The test brings one.

## The interface

```clojure
(defprotocol Shape
  (area [this])
  (perimeter [this]))

(defn make-composite [shapes])           ;; returns a Shape
(defn scale [shape factor])              ;; returns a Shape

(perimeter (->Rectangle 3 4))            ;=> 14
(perimeter (scale (->Rectangle 3 4) 2))  ;=> 28
```

## Hints

- With another protocol: `(reify Greetable (greet [this] "Hi!"))` is an object that can only greet.
- `Math/PI` is the number that you'd expect.

## Run the tests

```bash
clojure -M:test -n clojure-course.polymorphism-and-protocols.ex-04-shape-protocol-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/polymorphism_and_protocols/ex_04_shape_protocol.clj`.
