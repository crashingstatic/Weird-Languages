# Exercise 10: Frames

## What you're learning

Programs on two machines send each other packets, and TCP carries them. But TCP knows nothing about
packets. It promises the right bytes in the right order, and delivers them in pieces of any size.

## The problem

These are the packets from exercise 07: a version, which is always 1, a type, a length of two
bytes, and a body. The other side sends three of them. You may receive one and a half, then a single
byte, and then the rest.

Write a receiver. It's given one piece after the other, and each time, it returns the packets that
are complete by now.

```erlang
{[], R1} = feed(<<1, 7, 0>>, new()),
{[{7, <<"hi">>}], R2} = feed(<<2, "hi", 1>>, R1),
...
```

What it needs to remember between two calls is up to you.

There's one more thing. If a packet begins with another version, then the other side is broken, or
it isn't the one that you think. More bytes won't make it better. Don't wait for them: stop at
once.

## The interface

```erlang
new()                  % a receiver that hasn't received anything
feed(Bytes, Receiver)  % {[{Type, Body}], Receiver}, oldest packet first
```

Search for: TCP message framing.

## Run the tests

From `languages/erlang/`:

```bash
./check 01/10
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/10`.
