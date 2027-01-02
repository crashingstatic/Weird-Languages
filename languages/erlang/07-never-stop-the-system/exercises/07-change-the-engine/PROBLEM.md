# Exercise 07: Change the Engine

## What you're learning

If you release a new version of a Java server, you start it next to the old one, send the new customers
there, and wait until the old ones have gone. Whoever stays connected for hours gets thrown out in the end.
And whatever the old one kept in memory must be in a database by then.

In 07/03, new code came into a running system. The code did the same as before, though.

## The problem

Many garages use this program, and each has a server that counts its cars:

```erlang
-module(garage).                                       % version 1. The state is a number
init(Cars) -> {ok, Cars}.
handle_call(arrives, _, Cars) -> {reply, Cars + 1, Cars + 1};
handle_call(leaves, _, Cars) -> {reply, Cars - 1, Cars - 1}.
```

Now there's a version 2. It also knows how many cars there were at most:

```erlang
-module(garage).                                       % version 2. The state is a map
init(Cars) -> {ok, #{cars => Cars, most => Cars}}.
handle_call(arrives, _, #{cars := Cars, most := Most}) ->
    State = #{cars => Cars + 1, most => max(Cars + 1, Most)},
    {reply, State, State};
handle_call(leaves, _, State = #{cars := Cars}) ->
    {reply, State#{cars := Cars - 1}, State#{cars := Cars - 1}}.

code_change(_OldVersion, Cars, _) -> {ok, #{cars => Cars, most => Cars}}.
```

`code_change` gets a state from the old version, and returns one for the new version. So far, nobody calls
it. And the garages that are running version 1 never close.

Bring all garages to the new version:

- None of them may forget its cars.
- The barriers are connected to their garage, and stay connected.
- Cars arrive whenever they want, also in the middle of it. They all get an answer, and a correct one.

Your function must work for other `gen_server` modules, too.

## The interface

```erlang
upgrade(Module, Servers, Load)   % the servers, which are now running the new version, in the same order
```

`Servers` is a list of pids, and all of them run this module. `Load()` loads the new version. You have to
call it once.

Search for: `code_change`, `sys:suspend`.

## Run the tests

From `languages/erlang/`:

```bash
./check 07/07
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 07/07`. There, `version(1)`
and `version(2)` load a version of `garage`.
