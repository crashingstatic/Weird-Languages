# Exercise 04: The Cheapest Route

## What you're learning

Cost has come into it. There are endlessly many ways from Oslo to Athens, if you fly in circles,
and only the cheapest interests you.

You know an algorithm for this. It has a priority queue, a set of cities that are done, and a loop
that starts in Oslo. And you know tables. In edit distance (03/06 of the Haskell module), each cell
only needed smaller ones. Here, Oslo needs Athens, and Athens needs Oslo.

In Prolog you say what a route is. **Then you say what the table should keep**:

```prolog
:- table cheapest(_, _, min).
```

For each question about two cities, the table only holds the smallest cost that was found so far.
If a smaller one comes along, it replaces the old one, and everything that depends on it is looked
at again.

## The problem

Write two predicates for the fares in the starter:

- `cheapest(From, To, Cost)`: you can fly from From to To, with one flight or more, and Cost is
  the lowest price.
- `route(From, To, Stops)`: Stops is a list of cities, with From first and To last, and flying it
  costs as little as possible.

One fare is negative. Rome wants tourists, and the airline pays you to go there from Lisbon.

## The interface

```prolog
cheapest(?From, ?To, -Cost)
route(+From, +To, -Stops)
```

## Hints

- Don't try to keep the route in the table. Once you know all lowest prices, you can recognize the
  first flight of a cheapest route. How?

## Run the tests

From `languages/prolog/`:

```bash
./check 08/04
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 08/04`.

## After it passes

The rules say what a price is. Nothing in them says "start in Oslo", so you can ask from where you
can get to Athens for 150.

[.solutions/old-way.pl](.solutions/old-way.pl) is Dijkstra's algorithm. It needs to know where it
starts. And it never looks again at a city that it's done with, since nothing cheaper can come
later. With the fare to Rome, something does. (If a *round trip* paid you money, there would be no
lowest price at all. What would the table do?)
