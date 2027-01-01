# Exercise 05: Animal Multimethods with Hierarchies

## What you're learning

`derive` says that one keyword is a kind of another: `(derive ::square ::rectangle)`. Multimethods know
about it.

## The problem

Build this tree:

```
::animal
  ::mammal
    ::cat
    ::dog
  ::bird
    ::sparrow
    ::parrot
    ::penguin
```

An animal is a map like `{:species ::cat :name "Whiskers"}`. Write two multimethods and a function:

- `sound` is `"meow"` for a cat, `"woof"` for a dog, `"chirp"` for a sparrow, `"squawk"` for a parrot and
  `"honk"` for a penguin.
- `locomotion` is `"walk"` for mammals and `"fly"` for birds. But penguins walk.
- `describe` is a sentence like `"Rex the dog says woof"`.

The test adds some species that you haven't heard of. It calls `derive`, and nothing else.

## The interface

```clojure
(sound      {:species ::cat :name "Whiskers"})   ;=> "meow"
(locomotion {:species ::cat :name "Whiskers"})   ;=> "walk"
(describe   {:species ::cat :name "Whiskers"})   ;=> "Whiskers the cat says meow"
```

## Hints

- `(name ::cat)` is `"cat"`.

## Run the tests

```bash
clojure -M:test -n clojure-course.polymorphism-and-protocols.ex-05-animal-multimethods-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/polymorphism_and_protocols/ex_05_animal_multimethods.clj`.
