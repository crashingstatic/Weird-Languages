# Exercise 09: State Machine DSL

## What you're learning

A macro sees your program before it runs. So it can refuse one that makes no sense.

## The problem

`defstate-machine` gets a name and a table, and defines a function:

```clojure
(defstate-machine turnstile
  {:locked   {:coin :unlocked}
   :unlocked {:push :locked}})

(turnstile :locked [:coin :push :coin])
;=> :unlocked
```

The function takes the first state and the events, one after the other, and gives the state at the end.
An event that the current state's row doesn't list changes nothing.

Every state has a row in the table. A table that leads to a state without one is a typo.
`defstate-machine` rejects it before the program runs, and the message names the state. For example, it
rejects `{:on {:push :of}, :off {:push :on}}`, and the message contains `:of`.

## The interface

```clojure
(defstate-machine name table)
(name state events)             ;; the state after all events
```

The table is always written out, as a map in the source code.

## Run the tests

```bash
clojure -M:test -n clojure-course.macros-and-code-as-data.ex-09-state-machine-dsl-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/macros_and_code_as_data/ex_09_state_machine_dsl.clj`.
