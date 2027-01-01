# Aspect 02: Terms with Holes

## What this teaches

`=` isn't assignment, and it isn't a test. It makes both sides the same, by filling in holes on
either side. This is called unification. A piece of data can have parts that nobody knows yet,
and you can hand it around, store it and compare it before anyone fills them in.

## Why it matters

Unification is the engine under everything that follows. It's also what's inside GHC's type
checker. In exercise 08 you'll write one, in three rules.

The last two exercises start the topic that the capstone is about: a protocol in which Alice and
Bob can't know everything that arrives. What they can't know is a hole, and someone else can
fill it.

## SICP mapping

Sections 4.4.2, "How the Query System Works", and 4.4.4, where SICP implements unification.
The `match` from your Clojure capstone was half of it, since only one side could have variables.
Here both can, and it's built in.

## Prerequisites

Aspect 01.

## Vocabulary introduced

- **Term**: all data in Prolog. `point(X, 3)` is a term with a name and two parts.
- **Unify**, `=`: make two terms the same by filling in holes, or fail
- `is`: compute the right side, and unify the result with the left
- `==`: identical already, with nothing filled in
- **Occurs check**: refuse to put a hole inside itself, as in `X = f(X)`
- `copy_term/2`: the same term, with new holes
- **Unbound**: still a hole

## Exercises

1. **Fill the Holes:** what makes these two the same?
2. **Equals Is Not Assignment:** `=` and `is` are different questions
3. **Take Apart and Build:** facts that draw lines and read them
4. **The Self-Filling Dictionary:** look up a value that isn't there yet
5. **Counting with Terms:** one definition adds, subtracts and splits
6. **Circuits Backward:** build an adder, and ask it for its input
7. **Same, or Could Be?:** three questions that sound alike
8. **Infer Types:** a type checker in three rules
9. **Messages with Holes:** what will Bob accept?
10. **Fresh Copies:** two conversations from one script

## When you're done

You see `null` or `Nothing`, and you think of what a hole would do in its place. You
can say what a term doesn't know yet, and you know which operations fill holes and which only
look.

## Where to go deeper

- "A Machine-Oriented Logic Based on the Resolution Principle" (Robinson, 1965): unification,
  as it was invented
- "Using Encryption for Authentication in Large Networks of Computers" (Needham and Schroeder,
  1978): the protocol from exercise 09. Don't look up what's wrong with it yet.
- *Types and Programming Languages* (Pierce), chapter 22: type inference by unification
