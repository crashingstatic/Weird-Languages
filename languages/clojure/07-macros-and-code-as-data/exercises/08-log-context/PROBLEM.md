# Exercise 08: Log Context

## What you're learning

A web server logs the request's id with every line. Passing it through forty functions is tedious, and a
global variable is wrong as soon as two requests run at once. Clojure has a third way.

## The problem

Write

1. a dynamic var `*log-context*`, `{}` at first.
2. `get-context`, which gives the current context.
3. `with-log-context`, a macro that adds to the context while its body runs. Afterwards the old one is
   back, also if the body throws. Two threads never see each other's context.

When the tests pass, try this in a REPL and explain what you see:

```clojure
(with-log-context {:user "ana"}
  (map (fn [_] (get-context)) [1 2]))
```

## The interface

```clojure
(get-context)                                ;=> {}

(with-log-context {:request-id "abc"}
  (with-log-context {:user "alice"}
    (get-context)))                          ;=> {:request-id "abc" :user "alice"}
```

## Hints

- Search for: clojure dynamic var binding.

## Run the tests

```bash
clojure -M:test -n clojure-course.macros-and-code-as-data.ex-08-log-context-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/macros_and_code_as_data/ex_08_log_context.clj`.
