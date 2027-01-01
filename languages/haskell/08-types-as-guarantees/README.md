# Aspect 08: Types as Guarantees

## What this teaches

A type can record a fact that doesn't exist at run time: this length is in meters, this text
was escaped, this door is open, this bug was reproduced. Each function says which facts it
needs and which one it creates. Leave out the step that makes a fact true, and the program
doesn't compile.

The second half is about a type with a very strong guarantee: transactions on shared memory.
You'll write a pool of workers with them, and search a tree on several cores.

## Why it matters

In aspect 02, types ruled out bad *values*. Here they rule out bad *sequences of steps*, and
that's where many vulnerabilities live: input that skipped the check, a session used before
the login, a report that nobody verified.

You know transactions from Clojure. There, nothing stops you from printing in the middle of
one. Here the compiler makes sure that a transaction does nothing that can't be undone. And
these can wait.

## SICP mapping

None. SICP's language has no types that are checked before the program runs. Chapter 3.4,
which you met in Clojure, uses locks. Exercises 06 to 09 don't.

## Prerequisites

Aspects 01 to 07.

## Vocabulary introduced

- **Phantom type**: a type variable that appears only on the left of a type's definition
- `DataKinds`: use the constructors of a `data` type inside other types
- `ST`, `runSTUArray`: change memory in place inside a pure function
- **GADT**: a type whose constructors each say exactly which type they make
- `STM`, `TVar`, `atomically`: transactions on shared variables, like Clojure's `dosync` and
  `ref`
- `retry`, `check`, `orElse`: wait for a change, wait until something is true, try one
  transaction or else another
- `coerce`, role annotations: convert between types that look the same in memory, and say when
  that's allowed
- `forkIO`, `evaluate`: start a thread, and work something out right now

## Exercises

1. **Units:** meters plus feet doesn't compile
2. **Tainted Input:** no query without an escape
3. **Door States:** a door whose type knows its state
4. **Sealed Mutation:** an array that changes, inside a pure function
5. **Typed Terms:** an evaluator that has no error cases
6. **Wait for Funds:** a transfer that waits until the money is there
7. **Whichever Comes First:** combine two functions that wait
8. **Confirmed Findings:** a report that can't be forged
9. **Worker Pool:** when is the work over?
10. **Parallel Search:** same answers, same order, more cores

## When you're done

When you see a check that everybody has to remember, you ask whether a type could remember
it instead. You also know where the guarantee ends, because you've forged one.

You now have every part of the capstone.

## Where to go deeper

- "Parse, don't validate" (Alexis King, 2019): the idea behind exercises 02 and 08
- "Ghosts of Departed Proofs" (Matt Noonan, 2018): phantom types, taken much further
- "Composable Memory Transactions" (Harris, Marlow, Peyton Jones and Herlihy, 2005): where
  `retry` and `orElse` come from
- *Parallel and Concurrent Programming in Haskell* (Simon Marlow, 2013), free online
