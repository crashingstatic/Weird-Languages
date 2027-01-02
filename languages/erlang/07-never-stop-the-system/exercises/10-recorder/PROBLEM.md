# Exercise 10: Flight Recorder

## What you're learning

In 05/08 and 05/09, you made up random calls until a server crashed, and then found the few that matter. But
the most interesting crashes happen to real customers. Here, one of those becomes a test that you can run.

## The problem

A coffee machine in an office is a process. Each thing that happens to it is a message: `brew`, `fill`,
`{badge, 17}`. After three weeks, it crashes. The log says `badarith`, and that the last message was `brew`.
That happens to be the most common message of all, and it usually works.

The program of the machine is a server as you know them from aspect 05, a state and a function. Its process
does nothing but this:

```erlang
hears({State, Handle}) ->
    receive
        Message -> {_Answer, NewState} = Handle(Message, State), hears({NewState, Handle})
    end.
```

Write a recorder that can be attached to any process:

- **`start`** begins to record. It returns when nothing can be missed any more. The process itself doesn't
  notice: it isn't changed, it gets no other messages than before, and it may crash as it likes.
- **`story`** is everything that the process has been sent since then. You can ask at any time, again and
  again, and also after the crash.
- **`shortest`** is for after a crash. It finds the few messages that are enough to get the same crash again.
  No process is needed for that.

The recorder belongs to nobody. It goes on if the process that started it has ended long ago.

## The interface

```erlang
start(Pid)                    % a recorder for this process
story(Recorder)               % the messages that it was sent, oldest first
shortest(Recorder, Server)    % the few that matter, in order. Or no, if the story doesn't crash the server
```

`Server` is `{State, Handle}`, with the state that the process had when the recorder was started.

Search for: deterministic replay. Exercise 08 told you where the trace flags are.

**The capstone uses this one.** There, you find out with it what broke a system of five machines.

## Run the tests

From `languages/erlang/`:

```bash
./check 07/10
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 07/10`. If your `luck` or
`shrink` isn't done yet, `./check --use-solutions 07/10` uses the reference versions.
