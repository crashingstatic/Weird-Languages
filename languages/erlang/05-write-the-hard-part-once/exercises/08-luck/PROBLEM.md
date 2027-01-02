# Exercise 08: Run 17

## What you're learning

Some bugs need several steps in the right order. In Haskell's 05/08, you let the computer look for one, in a
cache. QuickCheck did the work: it made the random calls, and remembered them. Now you build that part
yourself, for servers.

## The problem

Here's a waiting line, with an undo button for whoever has pressed `add` by accident. It's a server as you
know them, a pair of a state and a function:

```erlang
Line = {{[], []}, fun line/2}.

line(add, {Front, Back}) -> {ok, {Front, [x | Back]}};
line(undo, {Front, [_ | Back]}) -> {ok, {Front, Back}};
line(undo, {[], []}) -> {nothing, {[], []}};
line(take, {[X | Front], Back}) -> {X, {Front, Back}};
line(take, {[], []}) -> {empty, {[], []}};
line(take, {[], Back}) -> line(take, {lists:reverse(Back), []}).
```

It has been in use for two years, and about once a month it crashes. Nobody can say what they did before.

Write three functions that find out, for any server:

- **`fails`** asks a server a list of questions, one after the other, and says whether it crashed.
- **`calls`** makes a list of random questions. Each run has a number, and the number decides everything.
  Run 17 is the same list today and tomorrow, on your machine and on mine, and it doesn't matter which runs
  came before it, or whether there were any.
- **`find`** tries run 1, run 2 and so on, with 40 questions each, until one of them crashes.

The last promise of `calls` is the important one. If a colleague writes "run 48213 crashes", you don't want to
wait for 48,212 others.

`find` should do some thousand runs per second. What can you leave out?

## The interface

```erlang
fails(Server, Calls)           % {Reason, Stack} if a question crashes it, or else no
calls(Run, Choices, Length)    % a list of Length random elements of the list Choices
find(Server, Choices, Runs)    % {Run, Calls} of the first run that crashes, or none if all Runs are fine
```

`Server` is `{State, Handle}`. Any term in `Choices` can be a question.

Search for: stateful property-based testing, and what the functions with `_s` in the module `rand` are for.

**05/09 and later aspects use this one.**

## Run the tests

From `languages/erlang/`:

```bash
./check 05/08
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 05/08`. There, the waiting
line is `line()`, so `find(line(), [add, take, undo], 1000)` looks for the bug.
