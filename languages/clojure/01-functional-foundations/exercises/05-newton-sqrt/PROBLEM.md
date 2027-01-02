# Exercise 05: Newton's Square Root

## What you're learning

Recursion isn't just for "recursive data structures". A function that calls itself with a
better guess, until the guess is good enough, is a loop. This is SICP section 1.1.7
adapted to Clojure.

## The problem

Implement `sqrt` with Newton's method: start from the guess `1.0`, and improve it until
it's good enough.

- `improve` takes a guess and returns a better one.
- `good-enough?` says when to stop. It's in the starter already, and it works like
  SICP's: the square of the guess must be within a fixed distance of `n`.
- `sqrt` puts the two together.

The result must be within 0.01% of the real square root. That works for 2 and for 9. But
**for some numbers, this `good-enough?` stops much too early, and for others it never
stops.** Find out which numbers those are, and why. Then repair it.

`n` is always larger than 0.

## The interface

```clojure
(defn improve [guess n] ...)       ;; returns a better guess
(defn good-enough? [guess n] ...)  ;; true if it's time to stop
(defn sqrt [n] ...)                ;; returns the square root of n
```

## Hints

- Search for: Newton's method square root.
- `Math/abs` gives you the absolute value.
- You may write more functions than these three.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.functional-foundations.ex-05-newton-sqrt-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/functional_foundations/ex_05_newton_sqrt.clj`.
