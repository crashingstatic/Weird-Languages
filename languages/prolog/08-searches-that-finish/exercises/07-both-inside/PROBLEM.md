# Exercise 07: Both Inside

## What you're learning

A lock has one job: two threads must never be inside at the same time. You wrote one. How do you
know that it works?

Run it a million times, and it's fine. The next run, on a customer's machine, isn't. In 03/10 you
went through all orders of a few steps. A lock has no last step, since the threads come back for
more. **So the number of orders is endless. But the number of states isn't.** Each thread is at
one of a few lines, and each variable has one of a few values.

## The problem

Three locks are in [programs.pl](programs.pl): `naive`, `peterson` and `hurried`. You don't have
to look at how they're stored. Use these three:

- `start(Lock, State)`: before anybody has done anything.
- `step(Lock, Who, State0, State)`: thread Who, 1 or 2, runs its next line.
- `inside(Lock, Who, State)`: Who has the lock.

Write three predicates:

- `reachable(Lock, State)`: some order of steps leads from the start to State.
- `both_inside(Lock)`: both threads can be inside at once.
- `bad_order(Lock, Order)`: Order is a list like `[1, 1, 2]` that says whose turn it was. After
  it, both are inside. The shortest come first. **If there is none, it has to say no**, and not
  search forever.

## The interface

```prolog
reachable(+Lock, ?State)
both_inside(+Lock)
bad_order(+Lock, -Order)
```

`shortest` comes from 04/08.

## Hints

- Which of your three predicates always ends? Ask that one first.

## Run the tests

From `languages/prolog/`:

```bash
./check 08/07
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 08/07`.

## After it passes

For `peterson`, the answer is no, and it's a different kind of no than "I've tried a million
times". There are 20 reachable states, and you've looked at all of them.

It's a statement about the model, though. `hurried` is Peterson's lock with its first two lines
swapped, and a compiler or a processor may well do that to two writes in a row.
[.solutions/old-way.pl](.solutions/old-way.pl) tries the orders that come to mind: one thread
after the other, and both in turns. It finds the bug in `naive`. It says that `hurried` is fine.
