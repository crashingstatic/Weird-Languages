# Exercise 03: Agent Logger

## What you're learning

An **agent** does its updates later, on another thread, one after the other. `send` only puts one in the
queue and returns at once.

## The problem

`make-logger` and `log-message` are written. Write `get-logs`. It gives every message that the calling
thread logged before it asked, oldest first.

Write the obvious version first and run the test.

## The interface

```clojure
(defn make-logger [])
(defn log-message [logger message])
(defn get-logs [logger])    ;; ["first" "second" ...]
```

## Hints

- Search for: clojure agent await.

## Run the tests

```bash
clojure -M:test -n clojure-course.state-identity-concurrency.ex-03-agent-logger-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/state_identity_concurrency/ex_03_agent_logger.clj`.
