# Exercise 06: An Hour in a Millisecond

## What you're learning

Time is part of many programs: try again in a minute, give up after ten seconds, clean up every hour.
Soon you'll write some of them, and somebody has to test them.

## Notation

Erlang can send you a message later:

```erlang
Timer = erlang:send_after(10000, self(), tea),   % sends you `tea` in 10 seconds
erlang:cancel_timer(Timer).                      % you don't want tea after all
```

## The problem

A program cleans up after an hour. Its test takes an hour, so nobody runs it. Then somebody sets the hour
to 20 milliseconds for the test. It's fast now, and it fails about once a week, whenever the machine is
busy with something else. So people get used to a red test.

Write a clock that solves both problems. The programs in the rest of this course get it as an argument,
and use nothing else that has to do with time. Then a test can say how late it is:

```erlang
C = clock:start(),
clock:remind(C, 3600000, clean_up),
clock:pass(C, 3600000),             % an hour passes
receive clean_up -> done end.       % and this takes no time at all
```

## The interface

All times are whole milliseconds, and above 0.

```erlang
start()                     % a new clock. It shows 0
now(Clock)                  % what the clock shows
remind(Clock, Ms, Message)  % in Ms milliseconds, whoever called this gets Message. Returns a reference
cancel(Clock, Reference)    % ok. This reminder isn't wanted any more. Too late is no mistake
pass(Clock, Ms)             % ok. Lets time pass
```

- When `pass` returns, everybody whose time has come has been sent their message, and nobody else.
- The messages are sent in the order of their times. At the same time, whoever asked first comes first.
- `Message` can be anything, and it arrives just as it is.

Later exercises use your clock, so it's worth some care.

Search for: virtual time, fake clock.

## Run the tests

From `languages/erlang/`:

```bash
./check 03/06
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 03/06`.
