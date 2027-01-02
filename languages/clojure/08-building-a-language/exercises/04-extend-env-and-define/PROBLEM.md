# Exercise 04: Extend Env and Define

## What you're learning

An environment grows in two ways: a call brings names of its own, and a program defines new ones.

## The problem

**(a)** `extend-env` gives an environment with new names in it, for the body of a function. They hide
older ones of the same name. The old environment doesn't change.

**(b)** `define-var!` adds a name to the environment that it's given, or changes it there, and gives the
value. It never touches the environments around it.

One of the tests defines a name in the *outer* environment after the inner one was made. Which design
still works then?

`lookup-var` is given. An environment is a list of frames, as in exercise 03, and `()` is one without any
names.

## The interface

```clojure
(defn extend-env [env names values])    ;; (extend-env () ["x" "y"] [1 2])
(defn define-var! [env var-name value])
```

## Hints

- Search for: clojure zipmap.

## Run the tests

```bash
clojure -M:test -n clojure-course.building-a-language.ex-04-extend-env-and-define-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/building_a_language/ex_04_extend_env_and_define.clj`.
