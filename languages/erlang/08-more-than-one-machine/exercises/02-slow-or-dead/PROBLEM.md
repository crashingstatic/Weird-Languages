# Exercise 02: Slow or Dead

## What you're learning

A monitor works across machines too. The `'DOWN'` message gives the reason, as always, and there's one reason
that you haven't met: `noconnection`.

## The problem

An important process runs on another machine. You want to know how it's doing. It answers
`{ping, From, Ref}` with `{pong, Ref}`, whenever it gets to that.

**(a)** `about(Pid)` says what you know about it: `alive`, `dead` or `cant_tell`. It must never say more than
you know.

**(b)** There may only be one such process. If it's gone, you want to start another one. `replace(Pid, Start)`
does that with `Start()`, or returns `Pid` if it isn't safe to start another.

The tests let it crash, keep it busy, cut the connection, and pull the plug of its machine.

## The interface

```erlang
about(Pid)            % alive, dead or cant_tell
replace(Pid, Start)   % Pid, or what Start() returns
```

## Run the tests

From `languages/erlang/`:

```bash
./check 08/02
```

Fill in the blanks in [starter.erl](starter.erl). To try it out yourself, run `./ask 08/02`.
