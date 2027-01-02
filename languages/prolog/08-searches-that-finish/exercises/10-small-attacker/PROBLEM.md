# Exercise 10: A Small Attacker

## What you're learning

How do you find out whether a login can be broken? You try the attacks that you know. Someone
else's attack is one that you don't know.

You have all the parts now. 04/10 says what Eve can build from what she has heard. 03/10 tries
every order. 08/09 says that small cases are enough to find most bugs. Put together, that's **an
attacker who tries everything**, as long as it's small.

## The problem

Alice and Bob share a key. To check that it's really Bob at the other end, Alice sends a new
number, and he sends it back in a box that only this key can lock and open. Both can ask, and both
can answer. The scripts are in [programs.pl](programs.pl). Each is a list of steps,
`send(Message)` and `recv(Message)`, with holes for whatever isn't known yet.

Eve is the network. She hears all that's sent, and all that arrives comes from her. Write two
predicates:

- `buildable(Heard, Max, Message)`: Eve can build Message from what she's heard, and its size is
  at most Max. The size of a message that she has, whole or as a part that she can read, is 1. A
  pair or a box that she puts together has the size of its two parts, and 1 more. **She only uses
  what's in Heard**, so there's always an end. (`can_make` lets her use any name. Here, the names
  are in Heard.)
- `break_in(Runs, Heard, Max, Trace)`: Trace is a list of steps, with everything filled in, after
  which **the first of the Runs is finished**. The runs take turns in any order, and each `recv`
  gets a message that Eve can build, with a size of at most Max.

In the tests, all runs are Alice's own. Bob is on vacation. If one of them finishes, then Alice
believes that she has talked to him.

## The interface

```prolog
buildable(+Heard, +Max, ?Message)
break_in(+Runs, +Heard, +Max, -Trace)
```

`opened` comes from 04/10, and `next_step` from 03/10.

## Hints

- For `buildable`, count down, as in 07/09: how much is left for the second part, after the first?
- For `break_in`, what changes with a `send`? And with a `recv`?

## Run the tests

From `languages/prolog/`:

```bash
./check 08/10
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 08/10`.

## After it passes

Nobody told your program about this attack. It has a name, a *reflection*, and real protocols had
this hole. Eve gives Alice's question back to Alice, in a second conversation, and Alice answers
it herself.

[.solutions/old-way.pl](.solutions/old-way.pl) knows one attack: record it, and play it again.
That one works too, on a login that uses the same number twice.

Yours has a price. In a hole that nobody has filled yet, a `recv` tries every message that Eve can
build. From five things that she's heard, that's 54 messages with a size of up to 3, 1,034 up to
5, and 25,436 up to 7. That's for one `recv`, and most of these messages make no difference. The
capstone starts with that: **why choose a message before anybody has looked at it?**
