# Exercise 04: Death Notice

## What you're learning

You ask, and no answer comes. Is the server slow, or is it dead? `gen_server` waits for five seconds and
then gives up. That's too long if the server died right away, and too short if the question is a hard one.

## The problem

Write the general half yourself this time, for any pair of a state and a function `Handle`. And make `ask`
better than a clock:

- If the server is alive, `ask` waits for the answer, for as long as it takes.
- If the server dies before it has answered, for whatever reason, or if it was already dead, `ask` says so at
  once.

Whoever has an answer isn't interested in the server any more. If it dies an hour later, they don't get any
mail about it.

## The interface

```erlang
start(State, Handle)    % a new server: a process. Handle(Question, State) is {Answer, NewState}
ask(Server, Question)   % {ok, Answer}, or {died, Why}
```

`Why` is the reason why the server died, or `noproc` if it was already dead when you asked.

Search for: Erlang `monitor` and `demonitor`.

## Run the tests

From `languages/erlang/`:

```bash
./check 05/04
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 05/04`.
