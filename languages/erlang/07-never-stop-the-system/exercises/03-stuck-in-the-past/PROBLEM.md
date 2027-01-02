# Exercise 03: Stuck in the Past

## What you're learning

Java loads a class once, and then it stays. Erlang can load a module again while processes are running in
it, and nobody has to stop.

## Notation

Erlang keeps **two** versions of a module: the newest one, and the one before. Processes may run in either.
When a third version comes, the oldest one is thrown away, and whoever is still in it is killed.

`fun half/1` is a function that exists already, as a value: `lists:map(fun half/1, [2, 4])` is `[1.0, 2.0]`.
For a function of another module, it's `fun math:sqrt/1`.

## The problem

A museum has three gates, and a process at each of them counts visitors. The museum never closes. Every
night, a new version of the program is loaded, mostly with small changes that nobody notices.

On the first day, all is well. On the second day, too. Then the program is loaded for the second time, and
now:

- one of the gates is gone,
- another one crashes at the next visitor,
- and the third one has no problem at all.

Two lines of the starter need a small change each. You don't need a new function.

## The interface

```erlang
open()          % starts the three gates: [North, South, West]
visitor(Gate)   % how many have come through this gate, with this one. Or gone
```

The test loads your module again and again, with small differences. `new_version()` does this in `./ask`.

Search for: code replacement, fully qualified call.

## Run the tests

From `languages/erlang/`:

```bash
./check 07/03
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 07/03`.
