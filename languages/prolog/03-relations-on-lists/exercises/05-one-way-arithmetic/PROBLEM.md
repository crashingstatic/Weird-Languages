# Exercise 05: One-Way Arithmetic

## What you're learning

`joined` ran in every direction. Now add a number, and that ends. `is` needs to know its right
side, so a rule that contains it has a direction, just like a function.

That's worse than it sounds, because **nothing warns you**. Asked the other way around, such a
rule may raise an error, or give one good answer and then search forever. You need to find out
which questions are safe, and refuse the others.

## The problem

Write three predicates:

- `size(List, N)`: List has N items.
- `total(Numbers, Sum)`: the numbers add up to Sum. The total of the empty list is 0.
- `longer(List1, List2)`: List1 has more items than List2.

Then ask your `size` which lists have 3 items, in `./ask 03/05`. Press `;` once more than you
need, and have `Ctrl+C` ready.

Make `size` and `total` **refuse** to work with a list that isn't complete, instead of searching
forever. `must_be(list, List)` raises an error unless List is a list with a known end.

`longer` is different. It should also answer which lists are longer than `[a]`, and which are
shorter than `[a, b]`, and then end.

To compare numbers, write `N1 > N2`. There's also `<`, `>=`, `=<` (not `<=`), `=:=` for "equal"
and `=\=` for "different". Like `is`, they calculate both sides, so they need to know everything.

`size` and `total` should also work for a million items. A rule that has something left to do after
its recursive call must remember each unfinished step, and the tests only give you 128 MB. You had
the same problem in aspect 03 of the Clojure module.

## The interface

```prolog
size(+List, ?N)
total(+Numbers, ?Sum)
longer(?List1, ?List2)   % at least one of them has a known end
```

## Run the tests

From `languages/prolog/`:

```bash
./check 03/05
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 03/05`.

## After it passes

`+List` in the interface is now a promise that the code keeps. Real Prolog libraries work like
this wherever `is` decides the direction. `longer` never needed a number, so it kept all its
directions.

[.solutions/old-way.pl](.solutions/old-way.pl) works forward, so it looks finished. In most
languages it would be, since nobody can call it in any other way. The better cure is arithmetic
without a direction. That's aspect 06, and it starts with these predicates.
