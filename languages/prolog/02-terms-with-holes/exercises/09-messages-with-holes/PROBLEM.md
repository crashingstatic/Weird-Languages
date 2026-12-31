# Exercise 09: Messages with Holes

## What you're learning

This is the first piece of the capstone, where you'll find out how to break security protocols that
were published, believed, and wrong.

Two people who have never met want to be sure that they're talking to each other, over a network that
anyone can read and write to. So they send each other a few messages, in a fixed order. That's a
**protocol**. You need two ideas to read one:

- `enc(Message, pk(bob))` is a message in a locked box. Anyone can lock a box for Bob. Only Bob can
  open it. (`pk` is short for "public key".)
- A **nonce** is a random number that someone makes up for this conversation only. If Alice sends a
  new one to Bob in a box, and it comes back, then somebody must have opened that box.

## The problem

Alice and Bob use this protocol, from 1978:

```
1.  Alice -> Bob:   { Na, alice } locked for Bob      "I'm Alice, and here's my number Na."
2.  Bob -> Alice:   { Na, Nb } locked for Alice       "Here's Na back, and my number is Nb."
3.  Alice -> Bob:   { Nb } locked for Bob             "Here's Nb back."
```

It looks like one story. But nobody sees the whole story. Alice knows whom she's calling, and what her
own number is. She has **no idea** what Nb will be. Bob knows even less when it starts.

Write down what each of them does, as a list of steps in brackets: `[send(M1), recv(M2), send(M3)]`.
(Aspect 03 is about lists. Here you only need to write some.) Use a hole for everything that this
player can't know. If a hole gets filled in one step, it's filled in all later ones.

- `alice(Me, Partner, MyNonce, Steps)`: what Alice does.
- `bob(Me, MyNonce, Steps)`: what Bob does. Note what's missing from his arguments.
- `accepts(Steps, Message)`: the next step waits for a message, and Message would do.
- `reply(Steps, Message, Reply)`: the next step waits for a message. If it's Message, the step after
  that sends Reply.

Messages are built from these terms:

| Term | Meaning |
|------|---------|
| `pair(X, Y)` | X and Y together |
| `enc(M, pk(Person))` | M, locked for Person |
| any atom | a name or a nonce |

Then ask what Bob accepts as his first message, and look at the holes. **Bob will take anything of that
shape**, from anyone, as long as it's locked for him. His designer never said so.

## The interface

```prolog
alice(+Me, +Partner, +MyNonce, -Steps)
bob(+Me, +MyNonce, -Steps)
accepts(+Steps, ?Message)
reply(+Steps, +Message, -Reply)
```

## Run the tests

From `languages/prolog/`:

```bash
./check 02/09
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 02/09`.

## After it passes

You wrote no code that receives a message, checks its parts, stores the nonce, and builds an answer.
The script has a hole in two places, and that does it all.

[.solutions/old-way.pl](.solutions/old-way.pl) writes down the conversation as it's meant to go: Bob
expects Alice, and her number. In the usual tests everything works. But "what else would Bob accept?"
has no answer, because the assumptions are nowhere to be seen. The protocol was published in 1978, and
the attack on it in 1995. You'll find it yourself in the capstone.
