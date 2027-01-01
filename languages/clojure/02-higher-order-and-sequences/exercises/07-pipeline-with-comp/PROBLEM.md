# Exercise 07: Pipeline with Comp

## What you're learning

`comp` composes functions: `((comp str inc) 4)` is `"5"`, because `comp` works from right
to left. `partial` fixes the first arguments of a function: `((partial + 10) 4)` is `14`.
With the two, you can build a whole pipeline without ever mentioning the data that will run
through it.

## The problem

You're given a sequence of customer records (maps). Each customer has:

```clojure
{:name    "Alice"
 :region  "west"
 :active  true
 :orders  [{:total 120} {:total 80}]}
```

Implement `(active-order-total region)`. It returns a *function*. That function takes the
customers, and returns the sum of all order totals of the active customers in the region:

```clojure
(def west-total (active-order-total "west"))
(west-total customers)   ;; 300, for the customers in the test
```

Build it from `comp`, `partial`, and the functions you know.

## The interface

```clojure
(defn active-order-total [region] ...)
;; returns a function from a sequence of customers to a number
```

## Constraints

- No `fn`, no `#()`, no `let`, and no name for the customers. The test can't check that.

## Hints

- A keyword is a function: `(:region customer)` looks up `:region` in a map.
- `(mapcat f coll)` is for an `f` that returns collections. It joins the results into one
  sequence.

## Run the tests

From `languages/clojure/`:

```bash
clojure -M:test -n clojure-course.higher-order-seqs.ex-07-pipeline-with-comp-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/higher_order_seqs/ex_07_pipeline_with_comp.clj`.
