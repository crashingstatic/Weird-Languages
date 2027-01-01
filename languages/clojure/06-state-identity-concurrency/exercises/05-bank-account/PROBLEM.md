# Exercise 05: Bank Account

## What you're learning

Some updates need a decision first, such as "only if there's enough". The decision and the update have
to be one step.

## The problem

Write a bank account:

- `make-account` gives an account with an initial balance. It's an atom that holds the balance.
- `get-balance` reads the balance.
- `deposit` adds an amount, and always works.
- `withdraw` takes an amount off and gives `true`. If there isn't enough, it changes nothing and gives
  `false`.

Amounts are greater than 0. The balance is never below 0, no matter how many threads withdraw at once.

`withdraw` has to *say* whether it paid. `swap!` gives you the new balance. Is that enough to know?

## The interface

```clojure
(defn make-account [initial-balance])   ;; an atom that holds the balance
(defn get-balance [account])
(defn deposit [account amount])
(defn withdraw [account amount])        ;; true if it paid, false if there wasn't enough
```

## Hints

- Search for: clojure swap-vals!, compare-and-set!.

## Run the tests

```bash
clojure -M:test -n clojure-course.state-identity-concurrency.ex-05-bank-account-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/state_identity_concurrency/ex_05_bank_account.clj`.
