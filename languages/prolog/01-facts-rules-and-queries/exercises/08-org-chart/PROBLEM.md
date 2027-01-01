# Exercise 08: Org Chart

## What you're learning

So far you were given the facts. This time you decide what to write down as a fact, and what
follows from it.

The rule of thumb is the one you know from databases: **store each thing once, and derive the
rest.** The difference is that a derived relation here looks exactly like a stored one. In your
Clojure engine, a fact was a vector, `[?a :parent ?d]`, and a rule was a list, `(ancestor ?a ?d)`,
so whoever asked had to know which it was. Here nobody can tell, and nobody needs to.

## The problem

Here is a company:

> Dana runs it. Kim and Lee report to Dana. Max and Nora report to Kim. Omar reports to Lee.
> Pia reports to Max.

Write the facts, and then these predicates:

- `over(Boss, Person)`: Boss is above Person, at any distance.
- `peers(A, B)`: two different people report to the same manager.
- `same_level(A, B)`: two different people who are equally many levels below Dana. Kim and Lee are,
  and so are Nora and Omar.
- `shared_boss(A, B, Boss)`: Boss is above both A and B, who are different people.

The tests also hire someone, and ask again.

## The interface

```prolog
manages(?Manager, ?Person)      % directly. These are your facts.
over(?Boss, ?Person)
peers(?A, ?B)
same_level(?A, ?B)
shared_boss(?A, ?B, ?Boss)
```

`:- dynamic manages/2.` in the starter lets the tests add people while the program runs. Leave it
where it is.

## Run the tests

From `languages/prolog/`:

```bash
./check 01/08
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/08`.

## After it passes

Only one predicate holds data. The other four can't be out of date, because there's nothing in
them to update.

[.solutions/old-way.pl](.solutions/old-way.pl) stores the answers too, as you might cache them in
a second table. Every question works on the first day. When Quinn is hired, the cache doesn't
know.
