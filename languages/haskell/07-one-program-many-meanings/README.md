# Aspect 07: One Program, Many Meanings

## What this teaches

You can write a program against a list of *abilities*, such as "can tell the time" or "can
branch", and leave it to someone else to say what they do. The same code then runs for real,
runs in a test with a pretend clock, measures its own coverage, or follows every path at
once.

You'll first combine two effects in one type, and see why the order matters. Then you'll
write the last interpreter for your language, and three machines to run it on.

## Why it matters

It's dependency injection that the compiler checks. A function's type lists everything it may
do. A test can supply pure replacements, with nothing to reset, and code that you don't trust
can't do anything that isn't on the list.

It also changes what an interpreter is. In most projects, a coverage tool, a tracer and a
symbolic executor are separate programs that each repeat the language's rules. Here each one
is an instance of about ten lines.

## SICP mapping

Chapters 4.1 to 4.3. SICP takes the interpreter that you wrote in Clojure, and changes it three
times: to analyze before running, to be lazy, and to try every possibility. Here you'll write
one interpreter and change what it runs *on*.

## Prerequisites

Aspects 01 to 06.

## Vocabulary introduced

- **Monad transformer**, `StateT`, `ExceptT`: add an ability to another monad
- `lift`: use a step from the level below
- `runStateT`, `evalStateT`, `execStateT`: run with a state, and keep both results, only the
  value, or only the state
- `gets`, `modify`: read or change the state with a function
- `throwError`, `catchError`: fail, and carry on after a failure
- `MonadState`, `MonadError`: any monad that has a state, or can fail
- **Classes over monads**: a list of abilities, such as `Host` or `Machine`
- `forall m. ...`: must work for every `m`
- **Associated type**: a type that each instance picks, such as `Value m`
- `mapM_`, `when`, `unless`: do a step for each item, or only if something is true or false

## Exercises

1. **Two Effects at Once:** a calculator that has a stack and can fail
2. **Lift:** state and I/O in one block
3. **Order Matters:** two small programs, each with a serious bug
4. **StateT from Scratch:** your own transformer
5. **Test without Mocks:** an hour passes when the test says so
6. **Least Privilege:** a plugin that opens a file doesn't compile
7. **Machine:** one interpreter for every meaning
8. **The Ordinary Machine:** the normal meaning, checked against 02/09
9. **The Coverage Machine:** which branches do your inputs reach?
10. **The Every-Path Machine:** take both sides of every branch

## When you're done

You read a type such as `Host m => String -> m Bool` as a list of permissions. When you
write code that touches the outside world, you ask what it really needs. And you've seen the
capstone's main idea work, except that it still imagines crashes that can't happen.

## Where to go deeper

- "Monad Transformers Step by Step" (Grabmüller, 2006): an evaluator that gains one ability
  at a time
- "Finally Tagless, Partially Evaluated" (Carette, Kiselyov and Shan, 2009): the idea of
  exercise 07, in depth
- SICP 4.1.7, 4.2 and 4.3, to compare how each variation changes the interpreter
