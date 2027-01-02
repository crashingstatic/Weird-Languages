# Exercise 07: Not Now

## What you're learning

Some servers do different things at different times. You can't hang up a phone that isn't in use. In 01/08,
you wrote down the states of a visit, and whatever came at the wrong time was a bug. This time, it isn't.

## Notation

Erlang has another general half, for servers with states. It's called `gen_statem`:

```erlang
-module(phone).
-behaviour(gen_statem).
-export([start/0, tell/2, how_often/1]).                     % for everybody
-export([init/1, callback_mode/0, quiet/3, busy/3]).         % for gen_statem

start() -> {ok, Phone} = gen_statem:start(phone, [], []), Phone.
tell(Phone, Event) -> gen_statem:cast(Phone, Event).         % tells, and doesn't wait
how_often(Phone) -> gen_statem:call(Phone, how_often).       % asks, and waits for the answer

callback_mode() -> state_functions.                          % each state is a function
init([]) -> {ok, quiet, 0}.                                  % the first state, and what it remembers

quiet(cast, pick_up, N) -> {next_state, busy, N + 1};
quiet({call, From}, how_often, N) -> {keep_state_and_data, [{reply, From, N}]}.

busy(cast, hang_up, N) -> {next_state, quiet, N};
busy({call, From}, how_often, N) -> {keep_state_and_data, [{reply, From, N}]}.
```

- `{keep_state, NewN}` stays in the same state, and remembers something else.
- The list at the end contains **actions**: things that `gen_statem` should do. `reply` is one of them.

## The problem

A museum has a door that's controlled over a radio link. It's locked at first. Then it can be unlocked, and
after that, opened. While it's open, people can go in. Later, it's closed, and then it can be locked, or
opened again.

These are the events: `unlock`, `open`, `{enter, Who}`, `close` and `lock`.

Every event arrives, but they may overtake each other. Someone is at the door before it's open, or `open` is
there before `unlock`. That's nobody's mistake, and nothing may get lost:

**An event happens as soon as it's possible. If several are possible, the one that came first is first.**

```erlang
D = start(), [tell(D, Event) || Event <- [{enter, ann}, unlock, open]], inside(D)   % [ann]
```

## The interface

```erlang
start()              % a new door: a process. It's locked, and nobody is inside
tell(Door, Event)    % ok. Doesn't wait until it happens
inside(Door)         % everybody who has gone in, in order. It's answered at once, whatever the door does
```

Search for: the actions of `gen_statem`.

## Run the tests

From `languages/erlang/`:

```bash
./check 05/07
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 05/07`.
