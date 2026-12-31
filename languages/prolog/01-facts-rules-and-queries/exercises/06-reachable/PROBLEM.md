# Exercise 06: Reachable

## What you're learning

A rule can use itself. To say "X can reach Y", you don't describe a search. You say when it's
true:

- X can reach Y if there's a flight from X to Y.
- X can reach Y if there's a flight from X to somewhere else, and that place can reach Y.

There's no list of places to visit, and no order in which to visit them. **You define what a route
is, and Prolog looks for one.**

## The problem

Write three predicates about the flights in the starter:

- `one_stop(X, Y)`: you can get from X to Y with exactly one stop.
- `reachable(X, Y)`: you can get there with one flight or more.
- `via(X, Stop, Y)`: you can get from X to Stop, and from there to Y. Both parts can take several
  flights.

None of these flights go in a circle. Exercise 07 looks at what happens when they do.

## The interface

```prolog
one_stop(?From, ?To)
reachable(?From, ?To)
via(?From, ?Stop, ?To)
```

## Hints

- Write the two sentences above as two rules, almost word for word.
- In the second rule, put the flight first and `reachable` after it.

## Run the tests

From `languages/prolog/`:

```bash
./check 01/06
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/06`.

## After it passes

"From where can I get to Oslo?" is the kind of question that usually needs a second graph, with
every edge reversed. Here it's the same definition.

[.solutions/old-way.pl](.solutions/old-way.pl) writes out one, two and three flights, like a loop
with a fixed limit. It answers most of the tests. Then somebody adds a longer route.
