# Exercise 08: Fast Power

## What you're learning

The same function can take very different numbers of steps. Your `power` from exercise 06
needs a million multiplications for `b^1000000`. Twenty-six are enough.

## The problem

Implement `(fast-power b n)`, which returns `b^n` for `n` of 0 or more. The number of
multiplications must grow with the logarithm of `n`, and not with `n`. One test has an
exponent of a million million.

If you know `b^4`, how far is it to `b^8`? And to `b^9`?

`2^1000000` is far too big for a 64-bit integer. Clojure's `*` throws an
`ArithmeticException` on overflow instead of switching to big integers, so
multiply with `*'`, which switches automatically.

## The interface

```clojure
(defn fast-power [b n] ...)  ;; returns b^n with about log2(n) multiplications
```

## Hints

- Search for: exponentiation by squaring.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.functional-foundations.ex-08-fast-power-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/functional_foundations/ex_08_fast_power.clj`.
