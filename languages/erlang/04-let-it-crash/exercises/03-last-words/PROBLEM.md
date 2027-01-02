# Exercise 03: Last Words

## What you're learning

Sometimes a process exists for a single question. It works out the answer, and then it ends. You could
have it send you a message, as so far. But then there are two things to wait for: the answer, and the news
that there won't be any.

## Notation

```erlang
{Pid, Ref} = spawn_monitor(Fun)   % starts a process that's monitored from its first moment
```

## The problem

Run a function in a process of its own, and return what it returned. If it crashes, say why. The caller
must survive that.

There's a rule: **the new process doesn't send you anything.** There's no `!` in the starter, and you
don't need one. Still, the value has to get from one process to the other.

Once that works, the test has a function that returns something nasty.

## The interface

```erlang
run(Fun)   % {ok, Value}, or {crashed, Why}
```

`Why` is the reason, without the stack.

Search for: exit reason.

## Run the tests

From `languages/erlang/`:

```bash
./check 04/03
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 04/03`.
