# Exercise 03: Records Implementing Protocols

## What you're learning

A record is a type of its own, and it's also a map: `:name`, `assoc`, `dissoc` and `update` work on it.
This exercise is about where the two meet.

## The problem

1. `describe` an employee, as below.
2. `anonymize` gives back the employee without a name. `:name` is `nil` then, and everything else still
   works, `describe` included. It calls an employee without a name "Someone".

## The interface

```clojure
(def ann (->Employee "Ann" "nurse" 52000))

(describe ann)               ;=> "Ann (nurse) earns $52000"
(:name (anonymize ann))      ;=> nil
(describe (anonymize ann))   ;=> "Someone (nurse) earns $52000"
```

## Hints

- If `describe` stops working, read the *class* in the error message.

## Run the tests

```bash
clojure -M:test -n clojure-course.polymorphism-and-protocols.ex-03-defrecord-person-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/polymorphism_and_protocols/ex_03_defrecord_person.clj`.
