# Exercise 03: Is This Normal?

## What you're learning

Every process ends at some point, and its supervisor is told why. Not every end is a reason to start again.

## Notation

Each child can have a `restart`:

```erlang
#{id => oven, start => {bakery, oven, [230]}, restart => permanent}
```

The other two values are `transient` and `temporary`. The documentation of `supervisor` says what they mean,
and what counts as a normal end. That part is worth reading twice.

## The problem

A system has three parts. Each runs one of these functions in a process of its own:

- **`web_server`** answers requests, for as long as the system runs. It's never finished. If it ends
  nevertheless, somebody has made a mistake.
- **`backup`** copies all files, once. If it crashes halfway, it has to begin again. When it's done, it must
  not. Whoever watches it with a monitor is told how many files there were.
- **`forecast`** asks another company what the weather will be. They're often not available. The page works
  without it, and nobody wants to ask twice.

The number of files is a value, and it should leave the process at the very end. You did something like that
in 04/03. Who else hears it?

## The interface

```erlang
start()   % {ok, Supervisor}
```

The three processes are registered under their names.

## Run the tests

From `languages/erlang/`:

```bash
./check 06/03
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 06/03`.
