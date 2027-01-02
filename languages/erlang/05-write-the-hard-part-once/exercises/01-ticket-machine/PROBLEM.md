# Exercise 01: Ticket Machine

## What you're learning

Look at the servers that you've written so far. Each has a loop, a `receive`, an address to answer to, and
somewhere in between, a few lines about bank accounts or games. This aspect takes the two apart.

## Notation

Nothing new. But from here on, a **server** is a pair:

- a state, which can be any value, and
- a function `Handle(Question, State)`, which returns `{Answer, NewState}`.

This one is a light that counts how often it was switched on:

```erlang
handle(switch, {off, N}) -> {on, {on, N + 1}};
handle(switch, {on, N}) -> {off, {off, N}};
handle(how_often, {Light, N}) -> {N, {Light, N}}.
```

## The problem

A machine gives out numbers for a cloakroom, beginning with 1. Whoever leaves gives their number back, and
then it can be used again.

- `take` gives you a number that nobody has at the moment. If some have come back, it's the lowest of those.
  Otherwise, it's a new one, and that's always 1 more than the last new one.
- `{give_back, N}` is answered with `ok`. But if nobody has that number, somebody has made a mistake, and the
  answer is `nobody_has_it`.

The starter has everything that deals with processes and messages. It's complete, and you won't write it
again. What's missing is the machine: what it remembers, and what it does with a question. Try to
remember as little as possible.

## The interface

```erlang
start()                 % a new machine: a process
ask(Machine, Question)  % the answer
```

## Run the tests

From `languages/erlang/`:

```bash
./check 05/01
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 05/01`.
