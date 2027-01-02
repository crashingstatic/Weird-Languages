# Exercise 02: A Loop That Remembers

## What you're learning

Nothing in Erlang can be changed: no variable, no tuple and no map. Yet a program has to remember
things. This counter does.

## Notation

```erlang
Shop = spawn(fun() -> open_shop(monday) end)
```

`spawn` starts a process that calls `open_shop(monday)`, and returns its pid right away, while the
process gets to work. Once the function has returned, the process is gone. Whatever you send it after
that is thrown away, and nobody tells you.

## The problem

Someone counts the visitors of a museum, and makes mistakes. So the counter has an undo button, which
takes back the last change. Press it twice, and the last two changes are gone. If there's nothing left to
take back, it does nothing.

```erlang
C = start(), add(C, 2), add(C, 30), undo(C), add(C, 3), value(C)   % 5
```

Each counter is a process. It runs `loop`, which waits for one message, deals with it, and waits for the
next. The starter has everything except what the loop needs to know.

So where's the number, while the counter waits?

## The interface

```erlang
start()          % a new counter, at 0
add(Counter, N)  % counts N visitors. N can be below 0, if some have left
undo(Counter)    % takes back the last change that hasn't been taken back yet
value(Counter)   % the number
```

## Run the tests

From `languages/erlang/`:

```bash
./check 02/02
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 02/02`.
