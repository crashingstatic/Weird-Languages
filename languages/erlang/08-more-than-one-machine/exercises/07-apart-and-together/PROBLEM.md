# Exercise 07: Apart and Together

## What you're learning

If the connection is cut, you can wait until it's back. Or both halves go on alone, and sort it out later.

## The problem

A building has several doors, and each has its own computer. It sees who comes in and who goes out there, and
knows nothing about the other doors. Somebody can come in through the north door and leave through the south
door.

Each computer keeps a count. Whenever two of them have a connection, one sends its count to the other, which
merges it with its own. Nobody plans who meets whom, or how often. Two may not meet for a day, and then twice
in a minute. A count may be old when it arrives, because it took a detour.

Whatever happened, a computer must know how many people are inside, as far as it has heard: everyone who came
or went at any door, and nobody twice.

What's in a count is up to you. But it travels a lot, so it has to stay small: 1000 bytes, even after 100,000
visitors.

## The interface

```erlang
new()                % a count before anybody came
enter(Door, Count)   % somebody came in at the door of this computer
leave(Door, Count)   % somebody went out there
merge(Count, Count)  % what two computers know together
inside(Count)        % how many people are in the building
```

`Door` is an atom, and each computer only ever counts at its own door.

Search for: CRDT, grow-only counter.

## Run the tests

From `languages/erlang/`:

```bash
./check 08/07
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 08/07`.
