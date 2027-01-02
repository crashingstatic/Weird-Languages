# Exercise 04: Limit the Depth

## What you're learning

In 01/07 you had rules that were true, and never finished. You had to put them in another order.
If it had been someone else's program, or if the data had gone around in a circle, you couldn't
have done that.

A C program that never ends gets a timeout, and then you have nothing. You can't tell a running C
program "go on, but don't go deeper than 5 calls". It's the machine that makes the calls. (`cutoff`
in 03/09 of the Haskell module could do that, but only because you had built the search as a tree
yourself.)

**Here you are the machine.** You wrote the interpreter, and it's three clauses long.

## The problem

Write `solve_within(Depth, Module, Goal)`: Goal is true, and the proof isn't deeper than Depth.

- A fact has depth 1.
- A rule is one deeper than its deepest condition.
- Built-in goals and `true` don't count.

It must always end, whatever the rules look like. You can't change the programs in
[programs.pl](programs.pl): `ancestor` is the one from 01/07, before you fixed it, and `reachable`
runs on a map with a circle.

## The interface

```prolog
solve_within(+Depth, +Module, ?Goal)
```

`rule` and `built_in` come from 07/02.

## Run the tests

From `languages/prolog/`:

```bash
./check 07/04
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 07/04`.

## After it passes

The rules are the same ones that never ended, in the same order. You changed what "running" means.

[.solutions/old-way.pl](.solutions/old-way.pl) is the usual timeout: it counts the steps, and
stops when there are too many. That ends too. But it can't tell a long answer from an endless
search. A proof with many short branches uses up the budget, although no branch goes deep. Endless
searches go deep, and that's the thing to limit.
