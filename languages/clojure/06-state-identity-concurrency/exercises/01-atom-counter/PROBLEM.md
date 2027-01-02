# Exercise 01: Atom Counter

## What you're learning

Until now, every value stayed the way it was. An **atom** is a box for one value, and the box can hold
a different value later. You don't change the old value. You say which function makes the new one.

## The problem

Write a counter, and a high score:

1. `make-counter` gives a new counter. It starts at 0.
2. `increment` adds 1 to it.
3. `get-count` reads it.
4. `record-high!` gets an atom that holds the best score so far, and a new score. Afterwards the atom
   holds the better of the two.

## The interface

```clojure
(defn make-counter [])        ;; a new counter, at 0
(defn increment [counter])    ;; adds 1
(defn get-count [counter])    ;; the current value
(defn record-high! [best n])  ;; best is an atom
```

## Hints

- After `(def a (atom "Hi"))` and `(swap! a str "!")`, `@a` is `"Hi!"`. Where did `swap!` put the
  extra argument?

## Run the tests

```bash
clojure -M:test -n clojure-course.state-identity-concurrency.ex-01-atom-counter-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/state_identity_concurrency/ex_01_atom_counter.clj`.
