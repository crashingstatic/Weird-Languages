# Exercise 03: Environment Lookup

## What you're learning

Variables live in an **environment**. In Tiny, that's a list of **frames**, and each frame is an atom
with a map from names to values. The names are strings. The first frame is the innermost scope, and the
last one is the outermost.

## The problem

`lookup-var` finds the value of a name. A name can be bound more than once. The innermost one counts. A
name that's bound nowhere is an error: `"Unbound variable"`.

## The interface

```clojure
(lookup-var env var-name)

(lookup-var (list (atom {"x" 1}) (atom {"x" 2, "y" 3})) "x")   ;=> 1
```

## Run the tests

```bash
clojure -M:test -n clojure-course.building-a-language.ex-03-env-lookup-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/building_a_language/ex_03_env_lookup.clj`.
