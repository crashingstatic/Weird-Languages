# Exercise 10: Attack Paths

## What you're learning

You've written `reachable` for flights. The same two-line idea answers a question that companies
pay for: if someone gets into *this* computer, how far can they go?

And because it's a relation, the more useful question costs nothing extra: **starting from where
could someone reach the payroll?**

## The problem

An office has a small network. An intruder who controls one machine can take over the next one if
the two are connected, and either

- the next machine runs a program with a known flaw, or
- a password for the next machine is stored on the one they control.

Then they can go on from there. Write `takeover(Start, Target)`: someone who controls Start can
end up in control of Target.

None of the connections go in a circle. The tests also fix a flaw, and ask again.

## The interface

```prolog
takeover(?Start, ?Target)
```

The starter has these facts:

```prolog
connected(A, B)          % A can open a connection to B
runs(Machine, Program)
flawed(Program)          % there's a known way to break into it
password_on(A, B)        % A stores a password for B
```

## Run the tests

From `languages/prolog/`:

```bash
./check 01/10
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/10`.

## After it passes

A tool that maps attack paths usually builds a graph, and then runs a search over it from one
starting point. You described one step, and said that steps can follow each other. Prolog then
answered questions from both ends.

[.solutions/old-way.pl](.solutions/old-way.pl) is a proper graph search, with a queue and a set of
visited machines. (It uses lists, which are the subject of aspect 03.) It needs to know where it
starts. "From where?" would take another program.
