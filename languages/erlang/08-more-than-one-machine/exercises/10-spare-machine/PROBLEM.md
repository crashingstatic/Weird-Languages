# Exercise 10: Spare Machine

## What you're learning

The journal from 06/09 survives a crash, as long as its disk does. If the whole machine burns, only another
machine helps.

## The problem

A chat keeps its log on two machines, `main` and `spare`. Clients send them these messages:

```erlang
{post, Client, Id, Line}   % the answer is {done, Id}
{log, Client, Id}          % the answer is {log, Id, Lines}, oldest line first
```

At first, `main` answers, and `spare` says nothing to clients. If `main` seems to be dead, somebody sends
`take_over` to `spare`, and from then on that one answers. Remember exercise 02: `main` may be alive, and still
have clients.

Between the two, and to the clients, everything goes over the network from exercise 09. A client who gets no
answer asks again with the same `Id`, here or there. No answer is better than a wrong one.

- Once a line is `done`, every log that somebody asks for after that has it.
- Of any two logs that clients get, one is the beginning of the other.
- A line that was posted once is in the log once.
- As long as both machines can talk to each other, `main` answers everything. After `take_over`, `spare` does, whether
  `main` is there or not.

Write both machines, as a system for exercise 09. What they send each other is up to you. The tests give them
to your `bad_network`, which shows you what has to happen to break them.

## The interface

```erlang
main()                         % the state of main at the start
spare()                        % the state of spare at the start
handle(Name, Message, State)   % {[{To, Message}], NewState}. Name is main or spare.
```

Search for: synchronous replication, split brain.

## Run the tests

From `languages/erlang/`:

```bash
./check 08/10
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 08/10`.
