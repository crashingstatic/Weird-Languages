# Exercise 05: Bad Line

## What you're learning

TCP turns a network that loses, doubles and mixes up packets into a clean row of bytes. You've relied on that
since 01/10. How does it do that?

## The problem

A packet on this line can get lost. It can arrive twice. And each one takes its own time, about 10 ticks of a
clock, so a later one can overtake an earlier one. It never gets damaged. The way back is just as bad.

A list of messages has to go over it, and come out complete, in order, and each only once. Write both ends. As
in aspect 05, they're plain functions from a state to a state, without any processes. The test is the clock
and the line:

- With each tick, it calls `tick` for the sender, and puts the packets that it gets on the line.
- When one arrives at the other end, it calls `arrived`. That says which messages can be handed out now, and
  which packets go back.
- When one of those arrives at the sender, it calls `heard`.

What a packet looks like is up to you.

The line is long. If you wait for an answer after each message, then 100 messages take 2000 ticks, and the test
allows 100. And it isn't free: if nothing gets lost, every message should go over it once.

## The interface

```erlang
sender(Messages)            % a sender that has to deliver these
tick(Sender)                % {[Packet], Sender}: time goes by
heard(Packet, Sender)       % Sender: a packet came back

receiver()                  % a receiver that hasn't heard anything
arrived(Packet, Receiver)   % {[Message], [Packet], Receiver}: what to hand out, and what to send back
```

Search for: sliding window protocol, selective repeat.

## Run the tests

From `languages/erlang/`:

```bash
./check 08/05
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 08/05`.
