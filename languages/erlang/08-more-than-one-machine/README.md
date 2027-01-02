# Aspect 08: More Than One Machine

## What this teaches

A process on another machine looks like one next door: the same `spawn`, the same messages, the same
monitors. Since processes never shared anything, the code hardly changes. What changes is what you can *know*.
If somebody is silent, you can't tell whether they're slow, dead, or cut off from you.

## Why it matters

Two machines are supposed to be safer than one. Often they aren't, because each is sure of something that was
true a moment ago. Money is paid twice, two programs both believe that they're in charge, and an old value
comes back. Such mistakes need a message that gets lost at the wrong moment, so no ordinary test finds them.

Each exercise here has one such moment in it. Half of them don't even need a network: a protocol is a function
from a state to a state, and the test plays the network. In 09, you build a tool that searches for the
worst moment by itself, and in 10, it tests your own work.

## SICP mapping

The last part of section 3.4.2, "Concurrency, time, and communication". It asks what "shared state" can still
mean if messages take time. This aspect is about answers.

## Prerequisites

Aspects 01–07. Exercise 09 uses your code from 05/08 and 05/09, and 10 uses 09.

Exercises 01–03 start more Erlangs on your computer, and connect them. They end with the test.

## Vocabulary introduced

- **Node**: a running Erlang, with a name such as `'library@berlin'`
- `noconnection`: the reason in a `'DOWN'` message if the connection is gone
- **Split**: the machines are alive, and some can't reach the others

There are more words, such as quorum and fencing token. They name solutions, so you meet them in "Search for".

## Exercises

1. **Go to the Data:** three machines with a long text, and far too much traffic
2. **Slow or Dead:** somebody doesn't answer. What do you know?
3. **Only One:** two machines start the same service at the same moment
4. **Did It Happen?** You've sent a payment, and no answer came
5. **Bad Line:** messages get lost, doubled and mixed up
6. **Two Bosses:** the boss was only asleep
7. **Apart and Together:** several computers count the same people
8. **Two of Three:** three copies of a value, and one is always missing
9. **Bad Network:** find the order of messages that breaks a protocol
10. **Spare Machine:** a chat that survives when its machine burns down

## When you're done

You no longer ask "is it dead?". You ask what happens if you're wrong about that. And when somebody shows you a
design for several machines, you look for the message that arrives too late.

## Where to go deeper

- *Learn You Some Erlang for Great Good!* (Hébert), free online: "Distribunomicon"
- *Designing Data-Intensive Applications* (Kleppmann): the chapters about replication, and about trouble with
  distributed systems
- Reports on [jepsen.io](https://jepsen.io/analyses), about the holes that somebody found in well-known
  databases
