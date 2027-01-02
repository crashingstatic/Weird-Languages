# Exercise 09: Bad Network

## What you're learning

You've written four protocols in this aspect. How do you find out whether one of them has a hole? A test on a
real network would show you the few things that the network happened to do that day.

## The problem

Here, several machines are a value. Each has a name and a state, and one function says what each does when a
message arrives:

```erlang
#{nodes   => #{ann => 0, bob => 0},      % the state of each machine at the start
  sent    => [{bob, hello}],             % {To, Message}: what somebody has sent already
  handle  => fun(Name, Message, State) -> {[{To, Message}], NewState} end,
  promise => fun(Nodes) -> boolean() end}
```

The promise must be true at every moment, whatever the network does. It can lose messages, double them, delay
them as long as it likes, and cut machines off from each other. It can't change or invent any.

Write `find(System)`. It looks for a way to break the promise, and returns what has to arrive for that, in
order: `{broken, [{To, Message}]}`. Each one of these must be necessary. If it finds nothing, it returns
`holds`.

The same system always gives the same answer. In the tests, a few hundred runs with about 60 arrivals each are
plenty. It pays to think about what "lose", "double" and "delay" mean before you write any of them.

You have tools for two parts of this already: `luck:calls/3` from 05/08, and `shrink:smaller/2` from 05/09.

## The interface

```erlang
find(System)   % holds, or {broken, Arrivals}
```

Search for: Jepsen, deterministic simulation testing.

## Run the tests

From `languages/erlang/`:

```bash
./check 08/09
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 08/09`. There,
`too_soon()` is the smallest system with a mistake.
