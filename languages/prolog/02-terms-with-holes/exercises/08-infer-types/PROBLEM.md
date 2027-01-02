# Exercise 08: Infer Types

## What you're learning

In the Haskell module, GHC worked out the type of everything that you didn't annotate. It does that
with unification: a type that isn't known yet is a hole, and each use of the value fills in more of
it. Most of such a type checker is a unification engine. You already have one.

## The problem

Here is a tiny language. A program is one of these terms:

| Term | Meaning |
|------|---------|
| `num(3)` | a number |
| `var(x)` | the variable called `x` |
| `fun(x, Body)` | a function with one parameter, `x` |
| `call(F, Argument)` | a function call |

A type is `int`, or `(A -> B)` for a function from A to B. (The arrow needs the parentheses when
it's inside another term.)

Write `type_of(Program, Type)`. The rules are the ones you'd expect:

- A number is an `int`.
- A variable has the type that it was given by the function around it. If two functions around it
  use the same name, the inner one counts. If there's no such function, the program has no type.
- `fun(x, Body)` has the type `(A -> B)` if the body has type B, given that `x` has type A. Nobody
  tells you what A is.
- `call(F, Argument)` has type B if F is a function from A to B, and the argument has type A.

You'll need a helper that also knows the types of the variables around it. That's the environment
from your Clojure interpreter, with types in place of values. A chain like the one in exercise 04
works well, but this one must have an end.

**Some programs have no type.** `fun(x, call(var(x), var(x)))` passes a function to itself. Its
type would have to contain itself: A = (A -> B). GHC rejects `\x -> x x` for the same reason. `=`
doesn't check for that, because the check takes time. `unify_with_occurs_check(X, Y)` is `=` with
the check. Work out where you need it.

## The interface

```prolog
type_of(+Program, ?Type)
```

## Run the tests

From `languages/prolog/`:

```bash
./check 02/08
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 02/08`.

## After it passes

There's no code here that finds out what A is. The function rule leaves a hole, and by the time
the body has been checked, the body has filled it.

[.solutions/old-way.pl](.solutions/old-way.pl) calculates each type from the types of the parts,
bottom-up. That works as soon as an argument is there. But a function that's still waiting for its
argument has nothing to calculate from, so the author gave up on those. In exercise 07/09, rules
like these run in the other direction: you give a type, and get a program.
