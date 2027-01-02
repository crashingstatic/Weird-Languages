# Exercise 05: One Ticket Each

## What you're learning

The account in the last exercise knows what it can be asked. This time, nobody tells you in advance what
people will want to do with the value.

## The problem

In Clojure, an atom holds a value, and you change it with a function:

```clojure
(swap! cell inc)
```

Nobody's change gets lost, whoever else is at it. But there's a catch, and you met it in Clojure's 06/07:
`swap!` may call your function more often than once. So the function must not print a ticket, or send a
bill.

Write a cell in Erlang that works in the same way, without the catch. However many changes meet,

- each of them counts, and
- each function runs exactly once.

```erlang
C = new(5), change(C, fun(N) -> N * 2 end), change(C, fun(N) -> N + 1 end)   % 11
```

## The interface

```erlang
new(Value)          % a new cell: a process
value(Cell)         % what's in it
change(Cell, Fun)   % puts Fun(Value) in the place of Value, and returns it
```

Search for: why `swap!` may call its function again, and what a compare-and-swap is.

## Run the tests

From `languages/erlang/`:

```bash
./check 02/05
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 02/05`.
