# Aspect 06: Programs That Repair Themselves

## What this teaches

You decide in advance who starts whom again, and what may be lost. So recovery is in the shape of the
program, and not in the code of the parts that fail. In this aspect, you use Erlang's supervisor, write a
small one yourself, and learn when a restart doesn't help. Then you make state survive: in another process
first, and then in a file, where the power may fail after any byte. At the end, you write a tool that finds
out whether all of that works.

## Why it matters

Aspect 04 said that a process with a bug should die. But then it's dead. This is the answer to that. It also
makes you say which part of your state is precious, and most of it isn't. Once you've drawn that line, you
know where you have to be careful, and where you don't.

## SICP mapping

None. SICP doesn't deal with failure.

## Prerequisites

Aspects 01 to 05. Exercises 04 and 06 use `clock` (03/06), and 08 and 10 use `cage` (04/10).

## Vocabulary introduced

- **Supervisor**: a process that only starts others, watches them, and starts them again
- **Child specification**: how a child is started, whether it comes back, and how long it may take to go
- `one_for_one`, `rest_for_one`, `one_for_all`: who starts again together with the one that died
- `permanent`, `transient`, `temporary`: whether a child comes back always, after a crash, or never
- **Intensity**: how many restarts in a certain time are too many, so that the supervisor gives up as well
- **Error kernel**: the small part of a program that may not fail, because it has what nobody can replace
- **Poison message**: a job that kills everyone who touches it
- **Write-ahead log**: a file to which entries are only added, each before anybody relies on it

## Exercises

01 to 03 bring the notation for supervisors, and 09 the functions for files. The others bring none.

1. **Who Starts First?** A shop opens in the morning, and closes in the evening
2. **Who Goes with Whom?** Phones, cards, a pipeline and two buses
3. **Is This Normal?** Some processes end because they're done
4. **Your Own Supervisor:** in forty lines
5. **Stale Partner:** everybody is there again, and the numbers are wrong
6. **Know When to Quit:** a rare bug, or a file that somebody has deleted?
7. **Survivors:** the last evening of a campaign
8. **Poison Job:** one file stops the virus scanner, and you don't know which
9. **Journal:** the power fails while you're writing
10. **Monkey:** kill everything once, and see who keeps their promise

You'll need `journal` and `monkey` again in the capstone.

## When you're done

When you design a program, you draw the tree first: who depends on whom, and what's lost when this one dies.
You don't trust a system because it comes back. You ask what it promised, and try every moment at which that
could break.

## Where to go deeper

- *Learn You Some Erlang for Great Good!* (Hébert), free online: "Who Supervises The Supervisors?"
- [OTP Design Principles](https://www.erlang.org/doc/system/sup_princ.html): "Supervisor Behaviour"
- "It's About the Guarantees" (Hébert), a blog post on what a supervisor promises when it has started
- "All File Systems Are Not Created Equal" (Pillai and others, 2014): what really happens to files when the
  power fails, and how many well-known programs get it wrong
