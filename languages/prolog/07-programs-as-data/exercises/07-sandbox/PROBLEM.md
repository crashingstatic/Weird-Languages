# Exercise 07: A Sandbox

## What you're learning

Your service takes questions from strangers and runs them on your data. Most are harmless. One of
them deletes a file.

The usual protection reads the question first, and refuses it if there's anything bad in it. In
07/06 of the Haskell module, a type could promise that a plugin does nothing bad. Here there are no
types, and looking for bad words isn't the same. **The bad thing isn't there yet.** It gets put
together while the program runs, from two halves that look like nothing. The other usual protection
is a virtual machine.

You own the machine, and it's a few lines long.

## The problem

Write `safe_call(Allowed, Goal)`. It runs Goal, and gives all its answers. Allowed is a list of
`Name/N`, for the predicates that may be used. N is the number of parts.

- `true`, `(A, B)`, `(A ; B)`, `\+ A` and `call(A)` are always fine in themselves, but what's
  inside them has to be allowed, too. (`;` means "or".)
- Any other goal has to be on the list. If it's not, `safe_call` raises the error
  `not_allowed(Name/N)`, with `throw(not_allowed(Name/N))`. It must not run the goal, and it must
  not just fail.
- A goal that's still a hole when its turn comes can't be judged. Raise any error.

In the tests, the bad goal is `nb_setval(door, open)`, which changes a global variable. They look
at the door afterward.

## The interface

```prolog
safe_call(+Allowed, +Goal)
```

## Hints

- What does `safe_call(Allowed, (A, B))` do in your rules, if you call it with a hole for the
  goal? Check for that before anything else.
- `name_of` from 07/01 was one line. You can write it again here.

## Run the tests

From `languages/prolog/`:

```bash
./check 07/07
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 07/07`.

## After it passes

Every goal goes past the check at the moment when it's about to run, and at that moment it can't
hide what it is.

[.solutions/old-way.pl](.solutions/old-way.pl) looks through the whole question first, and then
runs it at full speed. For a `call(G)`, it has a hole and no name, so it lets that one pass, and
the stranger fills the hole later. The list of allowed predicates is a decision, too. Would you
put `findall/3` on it? It runs any goal that you give it.
