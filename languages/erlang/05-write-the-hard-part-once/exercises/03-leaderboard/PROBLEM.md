# Exercise 03: Leaderboard

## What you're learning

Nobody writes the general half themselves. Erlang has one, which has been in use since the 1990s, and it's
called `gen_server`. Most Erlang code that you'll ever see is the other half.

## Notation

This is the light from 01, as a `gen_server`:

```erlang
-module(light).
-behaviour(gen_server).
-export([start/0, switch/1, how_often/1, break/1]).    % for everybody
-export([init/1, handle_call/3, handle_cast/2]).       % for gen_server

start() -> {ok, Light} = gen_server:start(light, [], []), Light.

switch(Light) -> gen_server:call(Light, switch).         % asks, and waits for the answer
how_often(Light) -> gen_server:call(Light, how_often).
break(Light) -> gen_server:cast(Light, break).           % tells, and doesn't wait

init([]) -> {ok, {off, 0}}.                              % the first state

handle_call(switch, _From, {off, N}) -> {reply, on, {on, N + 1}};
handle_call(switch, _From, {on, N}) -> {reply, off, {off, N}};
handle_call(how_often, _From, {Light, N}) -> {reply, N, {Light, N}}.

handle_cast(break, {_, N}) -> {noreply, {off, N}}.
```

- `start`, `switch` and the others run in the process that calls them. The functions below `init` run in the
  server.
- `{reply, Answer, NewState}` is your `{Answer, NewState}` with a word in front.
- `gen_server:call` waits for five seconds. If there's no answer by then, the caller crashes.

## The problem

A colleague has written a leaderboard. It counts who has won how often. `won` and `table` work, and she only
added two small things this morning:

- If you ask for the `leader`, the whole leaderboard dies.
- `forget` removes a player. It hangs for five seconds, and then whoever called it dies. But afterward, the
  player *is* gone.

Find out why, and repair it. Each takes a line or two.

## The interface

```erlang
start()                 % a new leaderboard
won(Board, Name)        % ok. Name has won another game
table(Board)            % [{Name, Wins}], the best one first
leader(Board)           % the best one's name
forget(Board, Name)     % ok. Removes a player
```

If nobody has won anything yet, there's no leader, and nobody asks for one.

## Run the tests

From `languages/erlang/`:

```bash
./check 05/03
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 05/03`.
