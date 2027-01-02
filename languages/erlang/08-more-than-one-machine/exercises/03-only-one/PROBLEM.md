# Exercise 03: Only One

## What you're learning

`register` gives a process a name on its own machine. The module `global` does the same for all machines that
are connected:

```erlang
global:register_name(printer, Pid)   % yes, or no if somebody has this name already
global:whereis_name(printer)         % the process with this name, or undefined
```

If that process dies, its name is free again.

## The problem

Every machine has the same program, and when it starts, it wants to run a service that may exist only once.
Two machines start at the same moment. One may win. The other has to find out, and who it was, *before* it has
done any of the service's work.

`start(Name, Work)` starts the service in a new process, which runs `Work()`. It returns `{started, Pid}`, or
`{already, Pid}` with the process that was faster.

The last question cuts the connection between the two machines first. Before you run it: what do you expect?

## The interface

```erlang
start(Name, Work)   % {started, Pid} or {already, Pid}
```

## Run the tests

From `languages/erlang/`:

```bash
./check 08/03
```

Fill in the blanks in [starter.erl](starter.erl). To try it out yourself, run `./ask 08/03`.
