# Exercise 02: Wrap Anything

## What you're learning

A server is a pair of values now. So a function can take one, and give back another.

## Notation

A `fun` can have several clauses, like any other function:

```erlang
fun (open, N) when N > 0 -> {ok, N - 1};
    (close, N) -> {ok, N + 1}
end
```

## The problem

Write two functions. Each takes any server, and returns one that can do a little more. They don't know what
the server is about, and it doesn't know about them.

**`counted`** adds the question `calls`. The answer says how many questions the server inside has been
asked so far. `calls` itself doesn't count.

**`undoable`** adds the question `undo`. It takes back the last question that has changed something, and
then the one before, as in 02/02. The answer is `ok`, even if there's nothing to take back. Questions that
didn't change anything don't matter.

All other questions are answered as before.

```erlang
Up = {0, fun(up, N) -> {N + 1, N + 1}; (look, N) -> {N, N} end},
undoable(Up)            % a server that also knows undo
counted(undoable(Up))   % and now calls, too
```

Before you run the last question of the test, guess what it answers. Is `counted(undoable(Up))` the same
server as `undoable(counted(Up))`?

## The interface

```erlang
counted({State, Handle})    % a server: {NewState, NewHandle}
undoable({State, Handle})   % a server
```

The test starts your servers as processes, and asks them.

## Run the tests

From `languages/erlang/`:

```bash
./check 05/02
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 05/02`. There,
`ask_all(undoable(up()), [up, up, undo, look])` asks a server four questions.
