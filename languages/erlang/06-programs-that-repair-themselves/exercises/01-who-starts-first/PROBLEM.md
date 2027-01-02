# Exercise 01: Who Starts First?

## What you're learning

In aspect 04, you wrote processes that watch others. Erlang comes with one that does nothing else, the
**supervisor**. Most Erlang programs are a tree of them.

## Notation

A supervisor starts its children, and starts them again if they die. You write a module with a function
`init`, which tells it about the children:

```erlang
-module(bakery).
-export([open/0, init/1, oven/2]).

open() -> supervisor:start_link(bakery, tuesday).      % {ok, Pid}. Calls bakery:init(tuesday)

init(Day) ->
    {ok, {#{strategy => one_for_one}, [
        #{id => oven, start => {bakery, oven, [Day, 230]}, shutdown => 5000}
    ]}}.
```

- The children are started one after the other. For this one, the supervisor calls
  `bakery:oven(tuesday, 230)`. That must start a process with `spawn_link`, and return `{ok, Pid}` when the
  process is ready.
- When the supervisor ends, it asks the children to go. This one then has 5000 milliseconds to finish what it
  was doing. After that, it's killed. With `brutal_kill` instead of a number, it's killed at once.
- `register(oven, Pid)` gives a process a name. `whereis(oven)` is its pid, or `undefined`, and
  `oven ! hello` sends it a message. If nobody has that name, sending is a crash, with the reason `badarg`.

## The problem

A shop has four parts, and the starter has all of them: `door`, `music`, `store` and `till`. They're right
as they are. Only the supervisor's `init` is unfinished.

- Some parts need others when they start, or else the shop can't open.
- In the evening, there may be customers in the shop who haven't paid yet. Their money belongs in the
  books, too.
- One part won't go when it's asked to. Still, the shop must be closed within three seconds.

Who needs whom, and for what? It's all in the code. Read it before you try the 24 possible orders.

## The interface

```erlang
open(Tell)    % {ok, Shop}. Calls Tell(Event) whenever something happens
pay(Amount)   % somebody pays at the till
close(Shop)   % ok, when everybody has gone
```

## Run the tests

From `languages/erlang/`:

```bash
./check 06/01
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 06/01`. There,
`{ok, Shop} = open(fun(Event) -> io:format("~p~n", [Event]) end).` shows you what happens.
