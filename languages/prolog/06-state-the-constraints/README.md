# Aspect 06: State the Constraints

## What this teaches

`X #= Y + 2` is a fact about two numbers, and Prolog accepts it before it knows either of them.
So you change the order of work. First you say everything that must hold. Then Prolog removes what
can't be, and only what's left gets tried.

## Why it matters

Arithmetic finally runs both ways. A function that checks a serial number becomes one that makes
them, and nobody has to work out the inverse. If you've used an SMT solver such as Z3, you'll feel
at home. If you haven't, this is a gentle way in.

## SICP mapping

Section 3.3.5, "Propagation of Constraints". SICP builds the network by hand, and its first example
is Celsius and Fahrenheit, too.

## Prerequisites

Aspects 01 to 04.

## Vocabulary introduced

- **CLP(FD)**: constraint logic programming over finite domains, which means whole numbers.
  `:- use_module(library(clpfd)).`
- `#=`, `#\=`, `#<`, `#>`, `#=<`, `#>=`: facts about numbers that may not be known yet
- **Domain**, `in`, `ins`: the values that a number can still have
- **Propagation**: what follows from the facts, without trying anything
- `label/1`, `labeling/2`: now try what's left. `ff` starts with the number that has the fewest
  choices, and `min(X)` finds the smallest X first.
- `all_different/1`, `all_distinct/1`: the second one thinks harder
- `sum/3`, `scalar_product/4`, `cumulative/2`: facts about many numbers at once

## Exercises

1. **Arithmetic Both Ways:** 03/05 again, without the dead ends
2. **Narrow, Then Try:** SEND + MORE = MONEY
3. **The Check Digit:** and which typing mistakes it doesn't notice
4. **Run Length:** encode and decode, in one relation
5. **Sudoku:** the rules of the game are the program
6. **Choose Well:** 24 queens
7. **Serial Keys:** make keys with the function that checks them
8. **Fit the Formula:** find every rule that explains the receipts
9. **Schedule:** the best plan, and not just a good one
10. **Time Windows:** when can each of these things happen?

## When you're done

You state everything before you try anything. When someone shows you a check, you ask what it would
accept. When only one answer fits, you ask whether that's really the only one.

## Where to go deeper

- *The Power of Prolog* (Triska): "Combinatorial Optimization" and "Integer Arithmetic"
- "The Finite Domain Constraint Solver of SWI-Prolog" (Triska, 2012): how the library works
- *SAT/SMT by Example* (Yurichev), free online: the same kind of problem with Z3, and a lot of
  reverse engineering
