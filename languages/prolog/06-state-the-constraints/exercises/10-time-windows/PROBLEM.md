# Exercise 10: Time Windows

## What you're learning

Some protocols put the time into a message, and the receiver throws away messages that are more
than a few minutes old. To break one of these, it's not enough to know which messages to send. You
also need to know *when*, and that's a puzzle with several clocks. This exercise builds the piece
that solves it. It's a core piece for the capstone.

We'll practice in a kitchen. The oven is hot at minute 30, and the batter has to be in the oven
within 10 minutes after you've mixed it. When do you mix?

## The problem

Events is a list of names, in the order in which they happen. Two of them can happen in the same
minute. Rules is a list of these:

| Rule | Meaning |
|------|---------|
| `from(Event, T)` | Event happens at minute T or later |
| `until(Event, T)` | Event happens at minute T or earlier |
| `at_most(E1, E2, Max)` | at most Max minutes pass from E1 to E2 |
| `at_least(E1, E2, Min)` | at least Min minutes pass from E1 to E2 |

Write `earliest(Events, Rules, Times)`. Times is a list of `Event-Minute`, in the order of Events.
All minutes are from 0 to 1440, which is a day. Give the earliest schedule: no event can happen
earlier than in this one. If the rules contradict each other, the answer is no.

There must be only one answer.

## The interface

```prolog
earliest(+Events, +Rules, -Times)
```

## Hints

- The order of Events is a set of constraints, too.
- `label` tries small numbers first.

## Run the tests

From `languages/prolog/`:

```bash
./check 06/10
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 06/10`.

## After it passes

To mix at the right time, you need to know something that happens later. With constraints there's
no "later": the rule about the oven reaches the batter before anything has a time.

[.solutions/old-way.pl](.solutions/old-way.pl) does each thing as soon as it can. So it mixes at
minute 0, and at minute 30 the batter is ruined. It says that there's no schedule. For an attack
on a protocol, that mistake would mean "it's safe".
