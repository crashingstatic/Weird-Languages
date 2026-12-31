# Exercise 07: A Cut That Lies

## What you're learning

A firewall is a list of rules, and the first one that matches a packet decides. Every language has
a loop with a `return` for that, and it's ten lines.

Then someone asks: **"What gets in?"** The loop can't tell you. It takes a packet and gives a
verdict, and now you want the packets. Companies sell products that answer this question for real
firewalls, because so many of them let in more than their owners think.

The rules are right there. It ought to be the same program.

## The problem

The starter has the rules of a small network. A packet is `packet(From, Port)`. The first rule in
the file that matches it decides.

Write `verdict(Packet, Action)`, so that it answers all of these:

```prolog
verdict(packet(eve, 443), Action)     % what happens to this packet?
verdict(packet(eve, 443), accept)     % is it accepted?
verdict(packet(eve, Port), accept)    % on which ports does Eve get in?
verdict(Packet, accept)               % what gets in?
```

You'll want a `!`, a `once` or a `->` for "the first rule that matches". Try the obvious place for
it first, and look at what you get for the last question. **A cut decides, and it can't decide
well while there are still holes.**

## The interface

```prolog
verdict(?Packet, ?Action)
```

## Hints

- `host/1` and `port/1` in the starter list every sender and every port.
- What must be known *before* the first rule is chosen? And what mustn't have any influence on the
  choice?

## Run the tests

From `languages/prolog/`:

```bash
./check 04/07
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 04/07`.

## After it passes

There are two ways to get this wrong, and you've probably met both. If the packet isn't known yet,
the first rule matches it by filling it in, and all the others are gone. If the *action* is part
of the match, then asking "is it accepted?" skips the rule that drops it.

[.solutions/old-way.pl](.solutions/old-way.pl) is the loop with a `return`. For a real packet it
gives the right verdict. Asked who gets in, it names one and says that's all. That's the dangerous
kind of wrong, since nothing looks broken.
