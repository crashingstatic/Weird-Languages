# Exercise 03: Reduce Sum

## What you're learning

`reduce` takes a function, an optional initial value, and a collection.
It combines the elements one at a time by applying the function to the
accumulated result and the next element. It's the most general sequence
operation — both `map` and `filter` can be expressed in terms of `reduce`.

## The problem

Fill in the blanks of two functions:

- `(sum-all xs)` returns the sum of all numbers in `xs`.
- `(count-all xs)` returns the number of elements in `xs`, whatever they are.

Use `reduce`. Do not use `count`, a loop or explicit recursion.

## The interface

```clojure
(defn sum-all [xs] ...)    ;; returns the sum of all elements
(defn count-all [xs] ...)  ;; returns the number of elements
```

## Hints

- `reduce` with an initial value: `(reduce f init coll)`.
- `f` gets two arguments. To see which is which, try
  `(reduce (fn [a b] (str "(" a " " b ")")) "start" [1 2 3])`.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.higher-order-seqs.ex-03-reduce-sum-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/higher_order_seqs/ex_03_reduce_sum.clj`.
