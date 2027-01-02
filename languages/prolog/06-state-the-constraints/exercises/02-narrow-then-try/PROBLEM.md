# Exercise 02: Narrow, Then Try

## What you're learning

`solve` in your Haskell capstone had a range for each unknown. It judged a condition on whole
ranges, and if it couldn't be sure, it split a range and looked at both halves. This library can do
that too, but it does something else first. Each constraint removes the values that can't be right.
The others that share a number with it hear about that, and may remove some more. That's called
**propagation**, and it happens before Prolog tries anything.

If something is still open at the end, `label(Numbers)` tries what's left, one value after the
other. So a program has two parts: **say everything that's true, and then try.**

## The problem

Each letter is a digit.

```
    S E N D
  + M O R E
  ---------
  M O N E Y
```

The starter has this sum, and `solved` finds digits for it. Ask `solved(Letters)` in `./ask 06/02`.
The first answer is correct, and nobody would accept it. **What does everyone know about such a
puzzle that you haven't told Prolog?** Add it to `puzzle`, and ask again, until there's only one
answer. Don't try anything in `puzzle`. `solved` does that.

Then ask `puzzle([S,E,N,D,M,O,R,Y])`. Prolog hasn't tried one digit. See how much it knows.

## The interface

```prolog
puzzle(?Letters)     % Letters is [S,E,N,D,M,O,R,Y]. Only the constraints.
solved(?Letters)     % the same, with a digit for each letter
```

## Hints

- `Letters ins 0..9` gives every number in the list the same limits.
- The library also has facts about a whole list. Search for: clpfd global constraints.

## Run the tests

From `languages/prolog/`:

```bash
./check 06/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 06/02`.
