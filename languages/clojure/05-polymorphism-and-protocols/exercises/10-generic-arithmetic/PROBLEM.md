# Exercise 10: Generic Arithmetic

## What you're learning

SICP 2.5.2 mixes number types by **coercion**: an integer can become a rational, and a rational can
become a real, but not back.

## The problem

Build arithmetic over three types: `:integer`, `:rational`, `:real`.

- **Constructors:** `make-integer`, `make-rational`, `make-real`
- **Accessors:** `type-of`, `value-of`
- **Operations:** `add`, `mul`, `equ?`, `zero?`
- **Mixed types:** the answer has the higher type of the two

Three types make nine pairs. No operation may have a case for each pair: a fourth type should cost one
conversion, and one method for each operation.

The value of an integer is a plain number, and the value of a real is a double. A rational's value is
`[numerator denominator]` in lowest terms. As in exercise 04/05, its sign is on its numerator.

Your `zero?` has the same name as Clojure's, so the starter excludes the built-in one. To test a plain
number, call `clojure.core/zero?`.

## The interface

```clojure
(defn make-integer [n])
(defn make-rational [n d])
(defn make-real [x])
(defn type-of [x])
(defn value-of [x])
(defn add [a b])
(defn mul [a b])
(defn equ? [a b])
(defn zero? [a])

(value-of (make-rational 2 -4))                          ;=> [-1 2]
(type-of (add (make-rational 1 3) (make-integer 2)))     ;=> :rational
(type-of (add (make-real 0.5) (make-integer 2)))         ;=> :real
(equ? (make-integer 2) (make-rational 4 2))              ;=> true
```

## Run the tests

```bash
clojure -M:test -n clojure-course.polymorphism-and-protocols.ex-10-generic-arithmetic-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/polymorphism_and_protocols/ex_10_generic_arithmetic.clj`.
