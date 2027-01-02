# Exercise 01: Parse Atom

## What you're learning

In this aspect you build Tiny, a small Lisp. Every language needs a reader, which turns a string into
data that the evaluator can work with.

## The problem

The tokenizer and the parser are given. `parse-atom` turns a single token into a value:

- `"42"` and `"-7"` are whole numbers. Tiny has no other numbers.
- `"true"` and `"false"` are booleans.
- `"\"hello\""` is the string `"hello"`, without the quotes.
- Anything else is a symbol, such as `"+"`. A minus sign by itself is a symbol, and so is `"1+"`.

The results are filled in. You write the questions.

## The interface

```clojure
(parse-atom token)

(parse-atom "42")         ;=> 42
(parse-atom "true")       ;=> true
(parse-atom "\"hi\"")     ;=> "hi"
(parse-atom "+")          ;=> the symbol +
```

## Hints

- Search for: clojure re-matches re-find.

## Run the tests

```bash
clojure -M:test -n clojure-course.building-a-language.ex-01-parse-atom-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/building_a_language/ex_01_parse_atom.clj`.
