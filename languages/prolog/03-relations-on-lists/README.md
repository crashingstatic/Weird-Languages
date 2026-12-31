# Aspect 03: Relations on Lists

## What this teaches

You know recursion on lists. What's new is what you get for free: a finished definition also runs
in directions that you didn't plan. The rule that joins two lists also splits one, and finds
prefixes, suffixes and neighbors.

A list can also be used before it's complete. Its end can be a hole, and so can the things in it.

## Why it matters

Most Prolog programs are relations on lists. The main skill is to know which questions a
definition can answer, and which ones make it run forever. No other language makes you ask that,
since in other languages there's only one question.

Exercise 10 uses all of this to find a race condition. "Every order in which threads can run" is
a relation on lists.

## SICP mapping

Sections 2.2, on lists, and 3.3.2, "Representing Queues". SICP needs a pointer to the end of the
queue and an assignment. Exercise 07 needs a hole.

## Prerequisites

Aspects 01 and 02.

## Vocabulary introduced

- `[X|Xs]`: a list with X in front of the list Xs. `[]` is the empty one.
- **Direction**, or mode: which arguments are known when you ask. `+` is known, `-` is an answer,
  and `?` can be either.
- **Termination**: whether a question ends, after its last answer too
- **Accumulator**: an argument that carries what you have so far
- **Difference list**: a list together with the hole at its end
- `nth0/3`, `same_length/2`, `must_be/2`

## Exercises

1. **In the List:** which lists contain `x`?
2. **Joined:** join, split, and find the missing half
3. **Built from Joined:** four predicates, with one use of `joined` each
4. **Split or Join:** one relation instead of two functions
5. **One-Way Arithmetic:** find out where `is` stops you
6. **Labels Before They Exist:** jump to a line that you haven't reached
7. **Lists with a Hole:** a queue without pointers
8. **Groups:** runs of equal neighbors, in both directions
9. **A Street of Holes:** a puzzle that's nearly all blanks
10. **Every Order:** find the order that loses money

## When you're done

After you write a predicate, you ask it the other questions, and you press `;` once more to see
if it ends. When you need something that isn't known yet, you leave a hole and go on.

## Where to go deeper

- *The Power of Prolog* (Triska): "Termination" and "Data Structures"
- *The Art of Prolog* (Sterling and Shapiro): chapter 3 on recursion, chapter 15 on lists with a
  hole
- *Structure and Interpretation of Computer Programs*, section 3.4: why concurrent programs are
  hard, with a bank account
