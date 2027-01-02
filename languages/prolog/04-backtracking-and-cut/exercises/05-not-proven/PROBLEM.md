# Exercise 05: Not Proven

## What you're learning

You've used `\+` since 01/09. `\+ Goal` succeeds if Prolog can't find an answer to `Goal`. It
means **"not proven"**, and that's as good as "not true" only if the program knows everything
about the question.

It has a second catch. `owns(_, rex)` asks whether anyone owns Rex. But if `Pet` is still a hole,
`owns(_, Pet)` asks whether anyone owns *anything*. Someone does, so `\+ owns(_, Pet)` fails, and
it says nothing about which pets have no owner. **`\+` can't fill a hole. It can only look at
what's there.**

## The problem

The starter has three rules. Each gives the right answer to every yes-or-no question, and gets a
"which?" wrong. Find out why, and fix them.

- `stray(Pet)`: nobody owns this pet.
- `strangers(A, B)`: two different people who aren't friends.
- `absent(X, List)`: X isn't in List. X may not be known yet. Then this must stay true, whatever X
  turns out to be.

The first two can be fixed by moving a line. The third can't, so think about what the whole
statement means.

## The interface

```prolog
stray(?Pet)
strangers(?A, ?B)
absent(?X, +List)
```

## Hints

- For the third, what do you know about X and the first item? What about X and the rest?

## Run the tests

From `languages/prolog/`:

```bash
./check 04/05
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 04/05`.

## After it passes

A `\+` is safe once everything in it is known. That's a rule about the *order*, so nobody will
tell you when you break it.

[.solutions/old-way.pl](.solutions/old-way.pl) gets two of them right by finding candidates first
and testing them later. For `absent` there are no candidates. "Everything that's not in this list"
can't be listed. `dif` doesn't try. It writes the condition down, and keeps it until it matters.
