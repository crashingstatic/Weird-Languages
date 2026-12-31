# Exercise 08: Find the Wrong Rule

## What you're learning

A program gives a wrong answer. You set a breakpoint, step through it, and at every step you ask
yourself: is this still right? You're the one who knows what's right, and the debugger is only
there to show you things.

Turn that around. **The answer has a proof, and the proof is a tree of smaller answers.** The top
is wrong. If everything below a step is right, and the step itself is wrong, then its rule is the
one that made the mistake. There's no other place for it to be.

## The problem

Write `culprit(Module, Goal, Judge, Step)`:

- Goal is an answer that the program in Module gives, and it's wrong.
- `call(Judge, G)` succeeds if the goal G is right. In real life that's you, or an old version of
  the program. It takes time to answer, so **don't ask more than you have to.** One of the tests
  counts.
- Step is `G-Conditions`: the wrong goal G, all of whose conditions are right. Conditions is the
  list of these goals. If the mistake is in a fact, the list is empty.

If there are several, one is enough. [programs.pl](programs.pl) has two programs, each with a
mistake. Don't look for them. That's what you're writing this for.

## The interface

```prolog
culprit(+Module, +Goal, :Judge, -Step)
```

`why` comes from 07/05.

## Hints

- Start at the top, which is known to be wrong. What do you do if one of the conditions is wrong,
  too? And if none is?

## Run the tests

From `languages/prolog/`:

```bash
./check 07/08
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 07/08`.

## After it passes

This finds mistakes in programs that it has never seen, and that you may not understand. It needs
somebody who knows whether an *answer* is right. That's much easier to know than whether a rule
is.

[.solutions/old-way.pl](.solutions/old-way.pl) reports where the wrong answer came out. That's
what an assertion at the end of a function does, and it's rarely the function that's wrong. (This
idea is from Ehud Shapiro's thesis, "Algorithmic Program Debugging", from 1982.)
