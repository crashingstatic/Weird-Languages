# Exercise 04: Clean State

## What you're learning

You can make a process die with others, and you can read why it died. Now decide what happens next.

## Notation

Usually, an exit signal ends whoever gets it. A process can ask for a message instead:

```erlang
process_flag(trap_exit, true),
Pid = spawn_link(fun() -> exit(bored) end),
receive {'EXIT', Pid, Why} -> Why end        % bored
```

From then on, all exit signals come as messages to this process. `exit(Pid, kill)` is the exception:
nobody gets a message about that, and nobody survives it.

## The problem

In 02/05, a process owned a value, and others sent it functions. A shop uses one for its till. The value
is a list of all prices, and it starts with `[]`:

```erlang
Till = new([]),
change(Till, fun(Sales) -> [5 | Sales] end),
ask(Till, fun lists:sum/1)   % {ok, 5}
```

One morning, somebody sold something for `"seven"`. Nobody noticed, because the till only put it into the
list. In the evening, `lists:sum` crashed. They asked again, and it crashed again. They sold something
else, and it still crashed.

You can't check what comes in: you don't know what all these functions do, and next week there will be
others. You don't even know whether the `"seven"` is the only thing that's wrong in there.

But one thing must be certain: **after a crash, the till works again.** It may have forgotten what was in
it, and be as it was when it was new. An empty till is a nuisance. One that's wrong is worse.

The crash needn't come from a function. Somebody may kill the process that has the value. And if somebody
kills the process that `new` has returned, nothing of it may stay behind.

## The interface

```erlang
new(Value)          % starts a process, and returns its pid
ask(Cell, Fun)      % {ok, Fun(Value)}, or crashed
change(Cell, Fun)   % ok, and the value is now Fun(Value). Or crashed
```

Search for: fail fast, `trap_exit`.

## Run the tests

From `languages/erlang/`:

```bash
./check 04/04
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 04/04`.
