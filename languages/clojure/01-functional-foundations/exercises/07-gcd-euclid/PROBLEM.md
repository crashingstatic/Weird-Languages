# Exercise 07: GCD (Euclid)

## What you're learning

Euclid's algorithm is one of the oldest known algorithms. It computes the
greatest common divisor of two integers. Like `power`, it's a recursion with a shrinking
problem. This time, both arguments change.

## The problem

Implement `(gcd a b)`. This is how Euclid's algorithm finds the greatest common divisor of
1071 and 462, which is 21:

```
1071  462
 462  147
 147   21
  21    0
```

What takes you from one line to the next?

Handle the following edge cases:
- Either argument may be zero (the GCD of 0 and n is n).
- Arguments may arrive in any order.
- Arguments may be negative (GCD is always non-negative).

## The interface

```clojure
(defn gcd [a b] ...)  ;; returns the greatest common divisor of a and b
```

## Hints

- Search for: clojure mod, rem. Try both with a negative number.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.functional-foundations.ex-07-gcd-euclid-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/functional_foundations/ex_07_gcd_euclid.clj`.
