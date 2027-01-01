# Exercise 02: assoc and update

## What you're learning

`assoc` creates a new map with a key set to a value. `update` creates a new
map with a key transformed by a function. Neither mutates the original. This
is how you "change" immutable data — you don't; you make a new version.

## The problem

Given a person map `{:name "Alice" :age 30 :email "alice@example.com"}`:

1. `set-name`: return a new map with `:name` set to a given string.
2. `birthday`: return a new map where the person is one year older.

And for any map:

3. `move-key`: `(move-key {:a 1 :b 2} :a :c)` is `{:c 1 :b 2}`. If the first key isn't in the
   map, the map stays the same. The value can be anything, and the two keys can be equal.

## The interface

```clojure
(defn set-name [person new-name]) ;; returns person with :name replaced
(defn birthday [person])          ;; returns person with :age one higher
(defn move-key [m from to])       ;; returns m with the value of `from` under `to`
```

## Hints

- `(assoc {:a 1} :b 2)` is `{:a 1 :b 2}`.
- `(update {:a 1} :a - 5)` is `{:a -4}`.
- Search for: clojure dissoc, contains?.

## Run the tests

```bash
clojure -M:test -n clojure-course.data-and-abstraction.ex-02-assoc-update-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/data_and_abstraction/ex_02_assoc_update.clj`.
