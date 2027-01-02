# Exercise 01: The Lost Order

## What you're learning

If a Java program hangs, you take a dump of all threads, and read it. Here, one process can look at another
one while both are running.

## Notation

```
1> Pid = spawn(fun() -> receive stop -> ok end end).
2> process_info(Pid, status).
{status,waiting}
3> process_info(Pid, heap_size).
{heap_size,233}
```

`process_info(Pid, What)` is always a pair of `What` and the answer. The process that you ask about doesn't
notice anything.

## The problem

A customer calls: where's order 4711? Two hundred clerks work in this shop, and each of them is a process.
All are waiting, for the printer, for the bank or for lunch. So nobody answers questions.

An order is `{order, Number, What}`. It can be in one of three places:

| Answer | Where it is |
|--------|-------------|
| `unread` | Somebody has sent it to this clerk, who hasn't read it yet |
| `noted` | The clerk has kept it with `put(desk, Order)`. Each process has such a place for notes |
| `in_use` | It's the value of a variable, in a function that isn't finished |

The starter has a function for each of them, with blanks. The third one gets a text that's meant for people.
Look at one before you search in it.

## The interface

```erlang
find(Number, Pids)   % [{Pid, Where}]
```

Search for: `process_info`.

## Run the tests

From `languages/erlang/`:

```bash
./check 07/01
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 07/01`. There,
`{Clerks, _} = clerks(in_use)` starts two hundred of them.
