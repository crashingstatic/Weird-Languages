# Exercise 07: Nested Update

## What you're learning

Nothing can change a map. So what happens if you need to change a number that's three maps
down?

## The problem

You're given a data structure representing teams of players with stats:

```clojure
{:red  {:alice {:goals 3 :assists 5}
        :bob   {:goals 1 :assists 2}}
 :blue {:carol {:goals 7 :assists 1}}}
```

Clojure has `update-in` for this. `(update-in data [:red :alice :goals] inc)` returns all of
the data, with one more goal for Alice. **Write it yourself**, and then use it:

- `my-update-in`: given a map, a path, and a function, return the map with the function
  applied to the value at the end of the path. The path has at least one key, and can have
  any length. If a key isn't there, it's created, and the function gets `nil`.
- `inc-stat`: given the data, a team, a player, and a stat keyword, return
  the data with that stat incremented by 1. A stat, player or team that isn't there yet
  starts at 0.
- `add-player`: given the data, a team, and a player keyword, return the data
  with a new player added to that team with `{:goals 0 :assists 0}`. If the player is already
  there, nothing changes.

## The interface

```clojure
(defn my-update-in [m path f])
(defn inc-stat [data team player stat])
(defn add-player [data team player])
```

## Constraints

- Don't use `update-in` or `assoc-in`.

## Hints

- If the path has only one key, this is `update`.
- `(assoc nil :a 1)` is `{:a 1}`.

## Run the tests

```bash
clojure -M:test -n clojure-course.data-and-abstraction.ex-07-nested-update-test
```

**Your working file:** [starter.clj](starter.clj) in this folder — a symlink to `src/clojure_course/data_and_abstraction/ex_07_nested_update.clj`.
