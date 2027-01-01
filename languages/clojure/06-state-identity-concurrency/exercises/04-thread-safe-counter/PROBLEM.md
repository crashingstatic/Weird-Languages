# Exercise 04: Thread-Safe Counter

## What you're learning

`swap!` is safe on any number of threads. What you do with the atom before or after it isn't part of it.

## The problem

An order system hands out numbers: 1, 2, 3 and so on. Many threads ask at the same time.

- `next-id!` gives the next number.
- `take-ids!` gives `n` numbers in a row, for somebody who has `n` orders to send.

No number is ever given out twice, and none is skipped. `n` is at least 1.

## The interface

```clojure
(defn make-counter [])
(defn get-count [counter])     ;; the last number given out, 0 at first
(defn next-id! [counter])      ;; 1, then 2, ...
(defn take-ids! [counter n])   ;; (take-ids! c 3) might be [3 4 5]
```

## Run the tests

```bash
clojure -M:test -n clojure-course.state-identity-concurrency.ex-04-thread-safe-counter-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/state_identity_concurrency/ex_04_thread_safe_counter.clj`.
