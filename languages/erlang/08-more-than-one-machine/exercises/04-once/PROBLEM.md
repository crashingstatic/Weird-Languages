# Exercise 04: Did It Happen?

## What you're learning

Your computer asked the bank to pay 10 to the landlord, and no answer came. Maybe the request got lost.
Maybe the answer did, and the money is gone already.

## The problem

Here, everything between the client and the server goes through a function, `Send(To, Message)`. Most of
the time, that's the same as `To ! Message`. But a message can also get lost, arrive twice, or arrive
twice with an hour in between.

Write both sides: a server that's told its rules, and a function that asks it and returns the answer. What
the messages look like is up to you. The client never gives up. If Ann pays 10 once, then 10 are gone, and
if she pays 10 twice, 20 are gone, whatever happens on the way.

The rules are a pair, as in aspect 05: a state, and `Handle(Question, State)`, which returns
`{Answer, NewState}`. They know nothing about your messages, and can't help you.

## The interface

```erlang
start(Send, State, Handle)    % starts a server, and returns its pid
ask(Send, Server, Question)   % the answer, however long it takes
```

Search for: idempotency key, at least once.

## Run the tests

From `languages/erlang/`:

```bash
./check 08/04
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 08/04`.
