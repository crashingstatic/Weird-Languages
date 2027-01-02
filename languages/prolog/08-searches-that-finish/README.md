# Aspect 08: Searches That Finish

## What this teaches

"Nothing found" only means something if you've looked everywhere. In this aspect you'll make
endless searches end, and learn to say what a search has covered.

There are two tools. A table remembers which questions were asked already, so going in circles adds
nothing new. It's the cache from the Clojure module, together with the loop of your Datalog engine:
go on until nothing new appears. And if a problem is too large for that, you try *every* case up to
a small size, and say so.

## Why it matters

A tool that says "no bugs" must be able to say what it looked at. A lock that's right in a million
runs may be wrong in the next one. A lock that's right in all of its 20 states is right.

The last three exercises are the ground that the capstone stands on. It searches for attacks on
protocols, and it's only worth something if you can believe it when it finds none.

## SICP mapping

Section 4.4.3, "Is Logic Programming Mathematical Logic?". SICP shows that its query system can go
around in circles, and leaves the fix as an exercise.

## Prerequisites

All earlier aspects.

## Vocabulary introduced

- **Tabling**, `:- table p/2.`: remember each question and its answers
- `:- table cost(_, _, min).`: remember only the smallest one
- **Fixpoint**: the point where another round adds nothing new
- `tnot/1`, **undefined**: "not", for tables, and the third answer that it makes possible
- **State space**: every state that a system can get into
- **Partial order reduction**: skip an order if an equal one gets looked at
- `@<`: a fixed order for all terms
- **Small scope hypothesis**: most bugs already show in a small case, if you try all of them

## Exercises

1. **The One-Line Fix:** 01/07 again, and any order will do
2. **The Natural Grammar:** 05/06 again, the way you'd explain it
3. **Dead Code:** functions that only call each other
4. **The Cheapest Route:** a table that keeps the lowest price
5. **Neither Won Nor Lost:** games that can go on forever
6. **What Can It Point To?:** a pointer analysis in four sentences
7. **Both Inside:** find the hole in a lock, or show that there's none
8. **Skip Equal Orders:** a hundred orders instead of twelve billion
9. **Every Small Case:** test everything, the smallest first
10. **A Small Attacker:** break a login, by trying everything

## When you're done

When a tool tells you that it found nothing, you ask where it looked. Your own tools can answer
that.

## Where to go deeper

- "Tabling as a Library with Delimited Control" (Desouter, van Dooren and Schrijvers, 2015): how
  tabling can work
- *Software Abstractions* (Jackson): small cases, taken seriously, with the Alloy tool
- *Principles of Model Checking* (Baier and Katoen): state spaces, and partial order reduction
- "Pointer Analysis" (Smaragdakis and Balatsouras, 2015): exercise 06, for real programs
