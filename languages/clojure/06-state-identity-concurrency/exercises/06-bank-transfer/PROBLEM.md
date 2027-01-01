# Exercise 06: Bank Transfer

## What you're learning

When two identities have to change together, atoms aren't enough. You know the tool from exercise 02.

## The problem

- `make-account` gives an account with an initial balance.
- `get-balance` reads the balance.
- `transfer` moves money from one account to another and gives `true`. If there isn't enough, it changes
  nothing and gives `false`.
- `total-balance` adds up the balances of all accounts.

The test runs transfers in both directions at the same time, and asks for `total-balance` while they are
on their way. Every answer must be the total from the start, not just the last one.

## The interface

```clojure
(defn make-account [initial-balance])
(defn get-balance [account])
(defn transfer [from to amount])    ;; true, or false if there wasn't enough
(defn total-balance [accounts])
```

## Run the tests

```bash
clojure -M:test -n clojure-course.state-identity-concurrency.ex-06-bank-transfer-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/state_identity_concurrency/ex_06_bank_transfer.clj`.
