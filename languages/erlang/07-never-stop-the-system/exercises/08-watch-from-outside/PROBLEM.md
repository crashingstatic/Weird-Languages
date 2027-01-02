# Exercise 08: Watch from Outside

## What you're learning

Which code does a request use? Before you delete a function or change it, you'd like to know. In this
exercise, you find out in the running system, one request at a time.

## The problem

A shop handles many requests at the same time. Write a function that runs one of them, and returns its
answer, and also which functions of a module it has used:

```erlang
reached(checkout, fun() -> checkout:pay(card, 250) end)
% {paid, [{ask_bank, 1}, {pay, 2}, {round_up, 1}]}
```

- All functions of this module count, also those that aren't exported.
- Other requests run at the same time, and use the same module. They aren't to be seen in the list. And two
  of them may be watched at once.
- A request may start processes. What these do before the request returns counts, too. Work for a process
  that was there already doesn't count.
- It works for every module that Erlang can find, whether somebody has used it before or not.
- When `reached` returns, nobody is watched any more, and the caller finds nothing new in its mailbox.

You know most of what you need from 07/02. But `trace:process` and `trace:function` have more options than
you've seen there. Look them up in the documentation of the module `trace`.

## The interface

```erlang
reached(Module, Request)   % {Answer, Functions}. Request() is the answer
```

`Functions` is a sorted list of `{Name, Arity}`, with each function once.

Search for: `trace:session_create`, trace flags.

## Run the tests

From `languages/erlang/`:

```bash
./check 07/08
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 07/08`. There,
`checkout(ok)` loads the module of the example.
