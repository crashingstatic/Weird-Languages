# Exercise 06: Reachable

## What you're learning

You know this pair of rules. Your Clojure engine ran them in milestone 7:

```clojure
[(ancestor ?a ?d) [?a :parent ?d]]
[(ancestor ?a ?d) [?a :parent ?x] (ancestor ?x ?d)]
```

It told you *that* Alice is an ancestor of Dave. It couldn't tell you how, because its answers
could only repeat values that were already in the facts.

In Prolog, a rule can build something new. An argument can have parts, such as
`stop(madrid, direct)`. That isn't a call. It's data, like `Stop Madrid Direct` in Haskell, and you
don't declare it anywhere.

## The problem

Write four predicates about the flights in the starter:

- `route(X, Y, Route)`: Route is a way to get from X to Y. It's `direct` if there's a flight, or
  `stop(City, Rest)`: fly to City first, and Rest is the route from there. So
  `stop(madrid, direct)` has one stop.
- `one_stop(X, Y)`: you can get from X to Y with exactly one stop. You can say that with `route`.
- `reachable(X, Y)`: you can get there with one flight or more.
- `via(X, Stop, Y)`: you can get from X to Stop, and from there to Y. Both parts can take several
  flights.

None of these flights go in a circle. Your Clojure engine could handle a circle. Prolog can't yet,
and 01/07 shows why.

## The interface

```prolog
route(?From, ?To, ?Route)
one_stop(?From, ?To)
reachable(?From, ?To)
via(?From, ?Stop, ?To)
```

## Hints

- `one_stop(lisbon, To)` is a question about a route that you know something about, but not
  everything.

## Run the tests

From `languages/prolog/`:

```bash
./check 01/06
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/06`.

## After it passes

"From where can I get to Oslo?" is the kind of question that usually needs a second graph, with
every edge reversed. Here it's the same definition.

[.solutions/old-way.pl](.solutions/old-way.pl) writes out the routes with no stop, one stop and two,
like a loop with a fixed limit. It passes about half of the tests. Then somebody adds a longer
route.

`reachable` gives some answers twice now, once for each route. Your Clojure engine returned a set,
so you never saw that.
