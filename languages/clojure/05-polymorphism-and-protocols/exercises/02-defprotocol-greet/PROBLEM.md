# Exercise 02: Defining a Protocol

## What you're learning

A **protocol** is a named set of functions that choose their implementation by the type of their first
argument. In Java, a class names its interfaces when it's written, so a class that you didn't write
can't join later. Here it can.

## The problem

`greet` has to work for a `Person`, for a plain string, and for `nil`, when nobody told us the name. You
can't edit `String`, and `nil` has no class to edit.

Everything else, such as a number, should still be an error.

## The interface

```clojure
(greet (->Person "Alice"))   ;=> "Hello, Alice!"
(greet "Bob")                ;=> "Hello, Bob!"
(greet nil)                  ;=> "Hello, whoever you are!"
(greet 42)                   ; throws
```

## Hints

- Search for: clojure extend-protocol nil.

## Run the tests

```bash
clojure -M:test -n clojure-course.polymorphism-and-protocols.ex-02-defprotocol-greet-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/polymorphism_and_protocols/ex_02_defprotocol_greet.clj`.
