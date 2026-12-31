# Exercise 02: Narrow, Then Try

## What you're learning

Each constraint limits what its numbers can be. If one of them loses a value, the others that
share a constraint with it hear about it, and may lose some values too. That's called
**propagation**, and it happens before Prolog tries anything.

SICP builds a small system like that in 3.3.5, with connectors that pass on values. It can pass on
"this is 25". Yours can also pass on "this is at most 5".

If something is still open at the end, `label(Numbers)` tries what's left, one value after the
other. So a program has two parts: **say everything that's true, and then try.**

## The problem

Each letter is a digit, and different letters are different digits. The first digit of a number
isn't 0.

```
    S E N D
  + M O R E
  ---------
  M O N E Y
```

Fill in the constraints in `puzzle`. Don't try anything there. `solved` does that.

Before you run the tests, load it with `./ask 06/02` and ask `puzzle([S,E,N,D,M,O,R,Y])`. Prolog
hasn't tried one digit. See how much it knows.

## The interface

```prolog
puzzle(?Letters)     % Letters is [S,E,N,D,M,O,R,Y]. Only the constraints.
solved(?Letters)     % the same, with a digit for each letter
```

## Hints

- `Letters ins 0..9` gives every number in the list the same limits. `all_different(Letters)` says
  that no two are equal.

## Run the tests

From `languages/prolog/`:

```bash
./check 06/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 06/02`.
