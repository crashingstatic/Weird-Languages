# Exercise 09: Programs from Types

## What you're learning

In exercise 01/07 of the Haskell module, you got six types, and you wrote a function for each. It
was a surprise how little choice there was. The type `a -> b -> a` allows only one function.

If there's no choice, why did *you* have to write it?

In 02/08 you wrote down when a program has a type. You gave it a program and got the type. **Now
you have the type, and the program is the hole.** (You don't need to know Haskell for this.)

## The problem

Write `program_for(Max, Type, Program)`: Program has this Type, and it uses variables at most Max
times. The programs with the fewest uses come first.

| Program | Type |
|---------|------|
| `var(x1)` | the type of x1 |
| `fun(x1, Body)` | `(A -> B)`, if Body has type B when x1 has type A |
| `call(F, X)` | B, if F has type `(A -> B)` and X has type A |
| `pair(X, Y)` | `both(A, B)`, if X has type A and Y has type B |
| `first(P)`, `second(P)` | A, or B, if P has type `both(A, B)` |

The names a, b and c in a type are atoms, and they stand for types that you know nothing about.
There are no other ways to get a value of type `a`. Nobody can make one up.

Turning around the rules from 02/08 as they are doesn't get you far. For a `call`, you'd have to
guess A, and there's no end to types. **So think about what you'd do by hand:**

- You need a function. What must the program look like?
- You need a pair. What must it look like?
- You need an `a`. Where can it come from? Everything you have is in scope: some values, some
  functions, some pairs. Take one of them, and look at what you can get out of it.

Write programs in their simplest form: never `call(fun(...), ...)`, or `first(pair(...))`. Each
search has to end.

**A question to think about:** a Haskell programmer reads a type and says "there's only one
function like that". You ask your program, and it says so. Which of the two would you believe, and
why?

## The interface

```prolog
program_for(+Max, +Type, ?Program)
```

## Hints

- Count down. Every use of a variable takes 1, and what's left is passed on to the next part, as
  with an accumulator.
- If you have a function from A to B, then you have a B as soon as you've made an A.
- A new variable needs a name that isn't in scope yet. `x1` for the first, `x2` inside that one,
  and so on, is enough. `atom_concat(x, 1, Name)` gives `x1`.

## Run the tests

From `languages/prolog/`:

```bash
./check 07/09
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 07/09`.

## After it passes

Ask for `(a -> b)` and the answer is no: there's no such program with up to Max uses. Haskell has
one that never ends, but yours doesn't know that trick. Then ask for `((a -> a) -> (a -> a))`,
with Max 5, and look at what you get. These are the numbers 0, 1, 2, and so on, as functions. You
didn't mention numbers.

[.solutions/old-way.pl](.solutions/old-way.pl) makes programs and checks their types, which is
what you'd do in Haskell with a generator. It finds the short ones. Most of what it makes has no
type at all, and it can't know that before it's done. Tools like Idris and Agda have a key for
"fill in the rest", and it works like yours.
