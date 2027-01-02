# Exercise 02: Dominoes

## What you're learning

A monitor tells you about a death. Sometimes you don't want to be told. If one part of a team is gone, the
others should go as well, because alone they're of no use, or they even do harm.

## Notation

```erlang
link(Pid)                      % ties this process to Pid
Pid = spawn_link(Fun)          % starts a process that's tied to this one
```

A link has no direction. If one of the two ends, the other one gets an **exit signal** with the reason.
That's not a message, and no `receive` sees it. Whoever gets it usually ends on the spot, with the same
reason.

## The problem

Ten processes bake a cake together. If any of them crashes, all ten must go.

1. Which pairs have to be linked? Use as few as you can. The test links them, and then crashes one.
2. One of the ten finds that the cake is done, so nobody is needed any more. But if it simply ends, the
   other nine stay where they are, and wait forever. Why? Write what it must do instead.

## The interface

```erlang
pairs(Pids)   % [{Pid, Pid}], the pairs that must be linked
done()        % called by one of the ten. Afterward, nobody is left
```

## Run the tests

From `languages/erlang/`:

```bash
./check 04/02
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 04/02`.
