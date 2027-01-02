# Exercise 02: Ref Balance

## What you're learning

A **ref** holds a value like an atom does, but several refs can change together.

## The problem

1. `make-account` gives a new account, a ref that holds the initial balance.
2. `deposit` adds an amount to it.
3. `get-balance` reads it.

`deposit` is already there, and it's wrong. Fill in the other two, run the test, and let the error tell
you what's missing. Search for its message.

## The interface

```clojure
(defn make-account [initial-balance])
(defn deposit [account amount])
(defn get-balance [account])
```

## Run the tests

```bash
clojure -M:test -n clojure-course.state-identity-concurrency.ex-02-ref-balance-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/state_identity_concurrency/ex_02_ref_balance.clj`.
