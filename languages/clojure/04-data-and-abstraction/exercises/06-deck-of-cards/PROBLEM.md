# Exercise 06: Deck of Cards

## What you're learning

Modeling a domain — a standard 52-card deck — as plain Clojure data. Cards are
maps, the deck is a vector. Operations are just functions over collections.
No classes, no inheritance, no special framework.

## The problem

Implement:

- `make-deck`: returns a vector of all 52 cards. Each card is a map
  `{:suit s :rank r}` where suits are `:hearts`, `:diamonds`, `:clubs`,
  `:spades` and ranks are 1–13 (1 = Ace, 11 = Jack, 12 = Queen, 13 = King).
- `deal`: given a deck and `n`, returns a vector of two elements:
  `[hand remaining-deck]` where `hand` is the first `n` cards and
  `remaining-deck` is the rest, in the same order.
- `cards-of-suit`: given a deck and a suit keyword, returns only cards of
  that suit.
- `missing-cards`: you find some cards in a drawer. Which ones are missing for a full deck?
  Returns a set. There may be cards that you have twice.

For the last one in Java, you'd first have to write `equals` and `hashCode` for a class
`Card`. What do you have to write here?

## The interface

```clojure
(defn make-deck [])
(defn deal [deck n])
(defn cards-of-suit [deck suit])
(defn missing-cards [cards])
```

## Hints

- Search for: clojure for (it isn't a loop), and clojure set as a function.

## Run the tests

```bash
clojure -M:test -n clojure-course.data-and-abstraction.ex-06-deck-of-cards-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/data_and_abstraction/ex_06_deck_of_cards.clj`.
