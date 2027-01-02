# Exercise 01: Person Map

## What you're learning

How to create and access Clojure maps — the workhorse data structure you'll
use for almost everything. Keywords double as accessor functions, and maps are
the default way to represent entities.

## The problem

Define a map called `person` with three keys: `:name` (a string), `:age` (an
integer), and `:email` (a string). Then fill in the blank in `greet`:

- `(greet {:name "Alice"})` is `"Hello, Alice!"`.
- `(greet {})` is `"Hello, stranger!"`.

Don't use `if`, `cond` or `or`.

## The interface

```clojure
person  ;; a map with :name, :age, :email
(defn greet [p])  ;; returns "Hello, <name>!", or "Hello, stranger!" without a name
```

## Hints

- `{:a 1 :b 2}` is a map. `(:a {:a 1 :b 2})` is `1`, and `(:c {:a 1 :b 2})` is `nil`.
- Search for: clojure get default value.

## Run the tests

```bash
clojure -M:test -n clojure-course.data-and-abstraction.ex-01-person-map-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/data_and_abstraction/ex_01_person_map.clj`.
