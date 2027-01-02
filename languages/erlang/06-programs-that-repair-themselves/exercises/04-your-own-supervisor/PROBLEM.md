# Exercise 04: Your Own Supervisor

## What you're learning

You've used a supervisor three times. Now write a small one. There's no magic in it, only what you know
from aspect 04.

## The problem

Your supervisor looks after several functions that should always be running. Each has a name, and runs in a
process of its own.

- However such a process ends, its function is started again **one second later**. The pause is there
  because whatever went wrong is often still wrong a millisecond later.
- The others don't notice anything. And if a second one ends during that pause, its own second begins
  right then.
- When the supervisor is stopped, all of them go, and nobody is started anymore. Some won't go if they're
  only asked to.
- The supervisor can die, too. Then nobody is left to look after the others, so none of them may stay
  behind.

Time comes from your clock (03/06), so the test can let a second pass.

## The interface

```erlang
start(Clock, Children)   % the supervisor's pid. Children is a list of {Name, Fun}
children(Supervisor)     % [{Name, Pid}] of those that are running at the moment, in any order
stop(Supervisor)         % ok, when everybody is gone
```

Search for: `process_flag(trap_exit, true)`.

## Run the tests

From `languages/erlang/`:

```bash
./check 06/04
```

This one uses your 03/06. If it isn't finished, add `--use-solutions`. Write your code in
[starter.erl](starter.erl). To try it out yourself, run `./ask 06/04`.
