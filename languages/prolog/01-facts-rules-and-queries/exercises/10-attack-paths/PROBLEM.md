# Exercise 10: Attack Paths

## What you're learning

If someone gets into *this* computer, how far can they go? Companies pay to find out. And because
you're writing a relation, the more useful question costs nothing extra: **starting from where
could someone reach the payroll?**

## The problem

An office has a small network. An intruder who controls one machine can take over the next one if
the two are connected, and either

- the next machine runs a program with a known flaw, or
- a password for the next machine is stored on a machine that they control. **They keep every
  password that they find.**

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

## Hints

- If a question never ends, look at what your rule asks first, as in 01/07.

## Run the tests

From `languages/prolog/`:

```bash
./check 01/10
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/10`.

## After it passes

A tool that maps attack paths usually builds a graph, and then runs a search over it from one
starting point. But this isn't even a graph. Whether a step is possible depends on the whole way
that led there. You said when a machine is open, and Prolog answered questions from both ends.

[.solutions/old-way.pl](.solutions/old-way.pl) works like the engine from your Clojure capstone: it
starts with one machine, and adds others until nothing new comes out. (It uses lists, which are the
subject of aspect 03.) It needs to know where it starts. "From where?" would take another program.
