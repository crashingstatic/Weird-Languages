# Aspect 04: Backtracking and Cut

## What this teaches

The search is built in. When something fails, Prolog goes back to the last choice and takes the
next one. It's `dfs` from the Haskell module, and you can't swap it. So your job isn't to write the
search. It's to steer it: test early, try short answers first, and stop when you're done.

You'll also learn the cut, which throws choices away. Sometimes these are only wasted work.
Sometimes they were answers.

## Why it matters

This is where Prolog programs get fast, and where they go wrong. In exercise 04 you'll move one
test, and a program that was hopeless for 12 items answers at once. In exercise 07, a firewall
judges every packet correctly, and gives the wrong answer when you ask what gets in.

## SICP mapping

Section 4.3, "Nondeterministic Computing". Exercise 03 is SICP's puzzle from 4.3.2, which you know
from the Haskell module.

## Prerequisites

Aspects 01 to 03.

## Vocabulary introduced

- **Backtracking**: going back to the last choice that has something left to try
- **Choice point**: a place where Prolog could still go back to
- **Generate and test**: make candidates, and keep the ones that pass
- `between/3`, `select/3`: count, and take one item out of a list
- `findall/3`, `length/2`, `sum_list/2`, `msort/2`: all answers in a list, and what to do with it
- **Negation as failure**, `\+`: "I can't show it", which isn't the same as "it's false"
- **Cut**, `!`: commit to this rule, and to what was chosen so far. A **green** cut only saves
  work. A **red** one changes the answers.
- `( If -> Then ; Else )`, `once/1`: cuts with a limited reach
- `call/1`, `meta_predicate`: run a goal that somebody handed you
- **Iterative deepening**: exercise 08 is about it

## Exercises

1. **Try the Next:** Pythagorean triples, without a limit
2. **Collect the Answers:** count them, and find the best one
3. **Multiple Dwelling:** which rules does the puzzle need?
4. **Test Early:** the same test, in a better place
5. **Not Proven:** "which pets have no owner?"
6. **Cut the Rest:** less work, the same answers
7. **A Cut That Lies:** what gets through the firewall?
8. **Shortest First:** a search that can't get lost
9. **The Shortest Program:** swap two registers without a third
10. **What Eve Can Read:** a key that comes late opens a message from before

## When you're done

You can look at a slow search and say which test should move. When you see a cut, you ask which
answers it throws away. You don't trust a `\+` until you know that everything in it is filled
in.

## Where to go deeper

- *The Craft of Prolog* (O'Keefe): how to write programs that don't leave choices behind
- "Depth-First Iterative-Deepening" (Korf, 1985): why trying length 1, 2, 3 costs so little
- "Superoptimizer: A Look at the Smallest Program" (Massalin, 1987): exercise 09, for a real
  processor
