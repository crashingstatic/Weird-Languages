# Exercise 06: Know When to Quit

## What you're learning

A restart helps against bad luck. It doesn't help against a file that somebody has deleted. From the
outside, both look the same: something has crashed.

## The problem

Write `keep`. It runs a function in a process of its own, and when that process ends, for whatever reason,
it starts the function again at once. Unless there's no point.

Nobody tells you what's wrong with the function. You only see that it has ended. These are the cases that
your colleagues remember:

| What goes wrong | What should happen |
|---|---|
| A rare bug. It crashes once an hour | It goes on like this for years, and nobody is called |
| Once an hour, the database restarts. Then it crashes three times in a row before it works again | The same |
| A file is missing. It crashes at once, every time | Within a minute, `keep` gives up |
| The password is wrong. It waits for an answer for five seconds, and then it crashes, every time | The same |
| It has run for two days, with a crash every hour, and now the file is missing | The same |

To give up means that `keep` crashes, too, with the last reason. So whoever depends on it finds out. That may
be another `keep`, with a function that calls `keep`. Perhaps that one can help: if it starts again, it asks
for a new password.

And if the process that called `keep` is killed, the function may not go on running without anybody.

Time comes from your clock (03/06).

## The interface

```erlang
keep(Clock, Fun)   % runs Fun again and again. Never returns, but it can exit with {gave_up, Why}
```

`Why` is the reason why the last process ended. `keep` works in the process that calls it.

Search for: restart intensity, crash loop.

## Run the tests

From `languages/erlang/`:

```bash
./check 06/06
```

This one uses your 03/06. If it isn't finished, add `--use-solutions`. Write your code in
[starter.erl](starter.erl). To try it out yourself, run `./ask 06/06`.
