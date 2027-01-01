# Exercise 10: Deadlock and Fix

## What you're learning

Java, C++ and Go protect shared data with locks. So does Clojure, if you ask for it with `locking`. Then
you get the classic bug too.

## The problem

`transfer` in the starter hangs in the test.

1. Find out why. What does each thread hold, and what does it want?
2. Repair it, and **keep the locks**. Whoever holds the lock of an account can be sure that no transfer
   touches it. `make-account` may change as well.

One lock for the whole bank would work too, but then only one transfer runs at a time.

When the tests pass: exercise 06 had the same transfers and no such bug. What did the transaction do
that you had to do here?

## The interface

```clojure
(defn make-account [initial-balance])
(defn get-balance [account])
(defn transfer [from to amount])    ;; true, or nil if there wasn't enough
```

## Hints

- `(locking x ...)` takes the lock of the object `x`, runs its body, and lets go of it. In Java that's
  `synchronized (x) { ... }`.
- Search for: deadlock lock ordering.

## Run the tests

```bash
clojure -M:test -n clojure-course.state-identity-concurrency.ex-10-deadlock-and-fix-test
```

The test needs about 20 seconds to give up on the version in the starter.

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/state_identity_concurrency/ex_10_deadlock_and_fix.clj`.
