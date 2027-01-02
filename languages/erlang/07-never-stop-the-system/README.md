# Aspect 07: Never Stop the System

## What this teaches

A design can be right and still fail after a year, because too much work arrives, because something inside is
sick and nobody can see it, or because it needs a change. You'll deal with all three while the system goes on.

## Why it matters

Your tests run for seconds, and with as much work as you gave them. A real system runs for months, and its
customers don't ask whether it's a good moment. Most platforms leave that to other programs: a load balancer
in front, a log collector at the side, and a second copy to switch to for each new version.

Erlang was made for telephone exchanges, which may be down for a few minutes in a year. So it has all of this
inside. You can look at every process, watch every function, and exchange the code, in the system that your
customers are using. It works because processes share nothing. What you've learned about them pays off here.

## SICP mapping

None. In SICP, a program runs, gives its answer, and is done.

## Prerequisites

Aspects 01 to 06. You need your own `clock` (03/06), `crawl` (02/10), `cage` (04/10), `luck` (05/08) and
`shrink` (05/09), or `--use-solutions`.

## Vocabulary introduced

- **Back pressure**: whoever makes the work is slowed down by whoever does it
- **Load shedding**: refuse some work early, so that the rest is done in time
- `process_info`: what a process is doing, what's waiting for it, and how much memory it has
- **Reductions**: how much work a process has done so far
- **Trace session**: you're told about calls and messages of other processes
- **Old and current code**: the two versions of a module that can be in use at the same time
- `code_change`: turns a server's state into the one that the new version needs

## Exercises

1. **The Lost Order:** two hundred clerks, and none of them answers questions
2. **Who Did It:** something sets a price to 0 about once a minute
3. **Stuck in the Past:** three gates, and two of them don't survive the second night
4. **Too Much Work:** 50,000 photos, and a slow last step
5. **Say No Early:** a rush that's over, and a server that never recovers from it
6. **Find the Sick One:** a thousand processes, and a few that have a problem
7. **Change the Engine:** a new version with another state, and nobody gets disconnected
8. **Watch from Outside:** which functions did this one request use?
9. **Many Hands:** a crew for jobs that hang, crash, and kill whoever works on them
10. **Flight Recorder:** from a crash at a customer's to a test with two messages

You'll need `crew` and `recorder` again in the capstone.

## When you're done

You ask of every queue what happens when it gets longer. You know how to look into a running system without
changing it, and you've given one a new version while somebody was using it.

## Where to go deeper

- *Erlang in Anger* (Hébert), free online: about overload, and how to look into a system that's in trouble
- "Fail at Scale" (Maurer, 2015), ACM Queue: how Facebook chooses which requests to answer during a rush
- "Controlling Queue Delay" (Nichols and Jacobson, 2012), ACM Queue: CoDel, and why the age of what's in a
  queue says more than its length
- The documentation of the module [trace](https://www.erlang.org/doc/apps/kernel/trace.html), and "Compilation
  and Code Loading" in the [Reference Manual](https://www.erlang.org/doc/system/code_loading.html)
