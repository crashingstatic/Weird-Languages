# Exercise 08: Shortest First

## What you're learning

To find the shortest way through something, you'd write a breadth-first search. You need a queue,
a set of visited states, and a map from each state to the one before it, so that you can
reconstruct the path. That's fifty lines in Java, for each kind of problem.

Prolog's own search goes deep first, and it can get lost. But it also searches **only through
answers that fit what you already know.** So tell it how long the answer is. Ask for an answer of
length 0, then for one of length 1, and so on. The first one you get is the shortest.

`length(List, N)` goes both ways. If neither is known, it gives you a list with no items, then a
list of one hole, then two.

## The problem

Write a search that works for any problem whose answer is a list:

- `shortest(List, Goal)`: Goal is true, and the shortest `List` comes first. Longer ones come
  after it.
- `shortest(Max, List, Goal)`: the same, but it gives up after lists of length Max.

`Goal` is a question that someone gives you as a term, like `route(a, d, Path)`. **`call(Goal)`
asks it.** The `:- meta_predicate` line in the starter is needed so that `Goal` is looked up in
the file it came from.

Then solve a puzzle with it. You have a jug for 3 gallons, a jug for 5 gallons, and a tap. The
jugs have no marks. How do you measure exactly 4?

- `move(Jugs0, Move, Jugs)`: a Move turns Jugs0 into Jugs. A state is `jugs(Small, Big)`. The
  moves are `fill(small)`, `empty(small)` and `pour(small, big)`, and the same for the big one.
  You pour until one is empty or the other is full.
- `measure(Gallons, Moves)`: the shortest list of moves from two empty jugs to a state where one
  jug has exactly that many Gallons.

## The interface

```prolog
shortest(?List, :Goal)
shortest(+Max, ?List, :Goal)
move(+Jugs0, ?Move, ?Jugs)
measure(+Gallons, -Moves)
```

`measure` never ends if there's no way to do it.

## Hints

- `between(0, Max, N)` gives you the lengths from 0 to Max.
- You'll want a predicate that says that a list of moves leads from one state to another. It's
  `reachable` from 01/06, with a list.
- `X is min(A, B)` calculates the smaller one.

## Run the tests

From `languages/prolog/`:

```bash
./check 04/08
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 04/08`.

## After it passes

Your search has no queue and no visited set. It does the short searches again for every length,
and that costs less than it seems: the last round is usually larger than all the others together.

[.solutions/old-way.pl](.solutions/old-way.pl) is the depth-first search you'd write by hand, with
a list of the states it has seen. It finds a way to measure 4 gallons, and it's not the shortest.
Its `shortest` collects all answers to compare them, and where there's a loop there are infinitely
many. You'll use yours for programs in the next exercise, for sentences in aspect 05, and for
attacks in aspect 08.
