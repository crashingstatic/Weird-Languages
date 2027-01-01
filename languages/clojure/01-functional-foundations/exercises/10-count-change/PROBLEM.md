# Exercise 10: Count Change

## What you're learning

Tree recursion applied to a combinatorial problem: counting the number of
ways to make change for a given amount using a set of coin denominations.
This is the second example in SICP section 1.2.2.

## The problem

Implement `(count-change amount)` that returns the number of ways to make
change for `amount` cents using US coin denominations: 1, 5, 10, 25, 50.

There are four ways for 10 cents:

```
10
5 5
5 1 1 1 1 1
1 1 1 1 1 1 1 1 1 1
```

And there's one way for 0 cents: no coins. A negative amount can't be changed at all.

The order of the coins doesn't matter: `10 1` and `1 10` are the same way for 11 cents.

## The interface

```clojure
(defn count-change [amount] ...)  ;; returns the number of ways to make change
```

## Hints

- You'll probably want a helper that takes the amount and the list of denominations.
- `[50 25 10 5 1]` is a list of numbers (a vector, to be exact). `(first coins)` is its
  first element, `(rest coins)` is everything else, and `(empty? coins)` says whether
  there's nothing left.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.functional-foundations.ex-10-count-change-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/functional_foundations/ex_10_count_change.clj`.
