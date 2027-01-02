# Aspect 04: Let It Crash

## What this teaches

A process can find out that another one has died, and why. It can also decide to die with it. With these
two, you'll stop code that never ends, free what a dead process was holding, and start again from a state
that you know is right.

## Why it matters

If something impossible has happened, you don't know what else is wrong. In most languages you go on
anyway, because the whole program would stop otherwise. You catch the error, log it, and hope that the rest
of the memory is fine. Haskell tries to rule the error out before the program runs, and that works for the
mistakes that a type can describe.

Erlang lets the process die. That's only a good idea because of the two aspects before this one: the
process shares nothing, so nobody else is damaged, and its death is a message, so somebody else can act.
This is what Erlang is known for, and it's hard to believe until you've seen it work.

## SICP mapping

None. SICP never asks what happens if a part of a program breaks.

## Prerequisites

Aspects 01 to 03.

## Vocabulary introduced

- **Exit reason**: why a process ended. `normal`, or a crash with its stack trace, or anything else
- `monitor`, `'DOWN'`: one process is told when another one ends
- `link`, **exit signal**: two processes that end together
- `trap_exit`: get exit signals as messages
- `kill`: the signal that nobody survives
- `try`: catch a crash in the process where it happens
- **Orphan**: a process that works for somebody who's gone

## Exercises

1. **Cause of Death:** five processes, and what became of them
2. **Dominoes:** ten processes that go together, or not at all
3. **Last Words:** get a result from a process that doesn't send you anything
4. **Clean State:** a till that has been wrong since this morning
5. **The Lock Holder Dies:** and everybody else waits
6. **Stop Anything:** run a function for 50 milliseconds, whether it likes that or not
7. **Everyone Goes:** nobody works on something that no one wants any more
8. **First Good Answer:** one mirror is down, one hangs, and one is slow
9. **Same Bug:** 1,000 crash reports came in overnight
10. **Cage:** run anything, with limits, and leave nothing behind

You'll need `same_bug` and `cage` again in later aspects.

## When you're done

When you see `try`, you ask what state the program is in afterward. You know who's told when a process dies,
and you can choose whether others go with it. And you can run code that you don't trust to work.

## Where to go deeper

- *Learn You Some Erlang for Great Good!* (Hébert), free online: "Errors and Processes"
- *Making reliable distributed systems in the presence of software errors* (Armstrong, 2003), chapter 4:
  where the idea comes from
- [Erlang Reference Manual](https://www.erlang.org/doc/system/ref_man_processes.html): "Processes", with the
  exact rules for links, monitors and exit signals
- "The Zen of Erlang" (Hébert), a talk that's also online as text
