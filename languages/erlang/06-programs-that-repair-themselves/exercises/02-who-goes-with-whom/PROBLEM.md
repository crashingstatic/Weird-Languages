# Exercise 02: Who Goes with Whom?

## What you're learning

If a child dies, its supervisor starts a new one. But sometimes that's not enough, because others have
lost something, too.

## Notation

The supervisor's `strategy` says who else has to start again:

```erlang
one_for_one        one_for_all        rest_for_one
```

A child can also be another supervisor, with a strategy of its own. In the starter, a system is written like
this:

```erlang
{one_for_one, [ann, bob]}                            % two processes
{one_for_one, [ann, {one_for_all, [bob, cat]}]}      % ann, and next to her a group of two
```

`ann`, `bob` and `cat` are names of processes. What they do doesn't matter here.

## The problem

Four systems. In each, one process dies. Whoever can't go on without it must start again with it. Everybody
else must be left alone, because a restart isn't free either.

- **`phones`**: `ann`, `bob` and `cat` are talking to customers. The line of one of them goes dead.
- **`cards`**: `dealer`, `left` and `right` play a game. If somebody disappears, so do their cards, and the
  others hold cards from a game that nobody can finish.
- **`pipeline`**: `reader` has a connection to a bank, which takes a minute to open. `parser` was told at
  its start where the reader is, and `writer` was told where the parser is. Nobody may go on with the
  address of someone who's gone.
- **`buses`**: `driver1` drives `guests1`, and `driver2` drives `guests2`. Without their driver, guests get
  off and begin again. A driver waits for new guests.

## The interface

```erlang
system(Name)   % {Strategy, Parts}. A part is a name, or again {Strategy, Parts}
```

Search for: supervisor restart strategy.

## Run the tests

From `languages/erlang/`:

```bash
./check 06/02
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 06/02`.
