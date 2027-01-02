# Exercise 06: Swap the Rules

## What you're learning

A program has a bug, and here's the corrected version. Usually you stop the old one, save what it knows, start
the new one, and tell everybody where to find it. During that time, nobody gets an answer.

## The problem

Write a server whose `Handle` can be replaced while it runs. It keeps its state, and its address. Many
processes know that address, and they shouldn't notice anything, except that the answers are different.

The new rules may need to remember something else than the old ones. So whoever brings them also brings a
function that makes the new state from the old one.

```erlang
S = start(0, fun(up, N) -> {N + 1, N + 1} end),
ask(S, up),                                                          % 1
swap(S, fun(up, {N, Ups}) -> {N + 10, {N + 10, Ups + 1}} end, fun(N) -> {N, 0} end),
ask(S, up)                                                           % 11
```

- Each question is answered by the old rules or by the new ones, and never by something in between. None gets
  lost.
- If the function for the state crashes, whoever wanted to swap crashes, and everything stays as it was.
- If `Handle` crashes, it's as in 05.

The server in 05/05 already does a lot of this. You can use it as it is:

```erlang
back_to_before:start(State, Handle)
back_to_before:ask(Server, Question)
```

If you do, you need neither `spawn` nor `receive` for this exercise. It may take you longer to find out how
than to write it.

## The interface

```erlang
start(State, Handle)            % a new server: a process
ask(Server, Question)           % the answer, or a crash
swap(Server, Handle, Convert)   % gives it new rules, and returns its pid. Convert(State) is the new state
```

`Handle` may have any questions, whatever you call yours.

Search for: higher-order functions, and the decorator pattern.

## Run the tests

From `languages/erlang/`:

```bash
./check 05/06
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 05/06`.
