# Exercise 01: Convert to `recur`

## What you're learning

A recursive function needs a stack frame for every call that isn't finished. `recur` jumps
back to the top of a `loop` instead, with new values for its names, and needs no frame:

```clojure
(loop [n 1000000]
  (if (zero? n)
    :done
    (recur (dec n))))
```

There's a condition: `recur` must be the last thing that happens.

## The problem

The starter has a recursive `factorial` in a comment. It's right, and for `n = 10000` it
runs out of stack.

Take it out of the comment for a moment, replace the inner `factorial` with `recur`, and run
the test. Clojure refuses to load the file, and the message says why. Which part of the line
is the problem?

Then fill in the blanks of the second version. It has one more name, `acc`.

## The interface

```clojure
(defn factorial [n])  ;; returns n! (n >= 0)
```

## Hints

- Search for: tail position.
- `*'` is the multiplication that can handle large numbers. You know it from 01/08.

## Run the tests

```bash
clojure -M:test -n clojure-course.recursion-and-recur.ex-01-convert-to-recur-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/recursion_and_recur/ex_01_convert_to_recur.clj`.
