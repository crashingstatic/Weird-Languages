# Aspect 07: Programs as Data

## What this teaches

Rules are terms, so a program can read them. An interpreter for Prolog, written in Prolog, is three
clauses long. You'll write it in exercise 02. In aspect 07 of the Haskell module, you left the
interpreter alone and gave it another machine. Here you change the interpreter, a line at a time,
and each change gives you a new language.

## Why it matters

Debuggers, explanations, sandboxes and coverage tools stop being products that you wait for. Each
of them is a small change to those three clauses. The programs that you use them on stay as they
are, and don't know about it.

## SICP mapping

Sections 4.1, "The Metacircular Evaluator", and 4.4.4, where the query system gets implemented.
Unification and search come from the Prolog underneath, so there's much less to write.

## Prerequisites

Aspects 01 to 05.

## Vocabulary introduced

- **Goal**: a question, as a term
- `call/N`: ask it, maybe with a few more arguments
- `=..`: between a term and a list of its name and its parts
- `clause/2`: find a rule, and get its body
- **Module**: a separate room for predicates. `programs:parent(X, Y)` asks in that room.
- **Meta-interpreter**: a program that runs programs in its own language
- **Proof tree**: an answer together with the reasons for it
- `throw/1`: raise an error

## Exercises

1. **Goals Are Terms:** put a question together, and ask it
2. **Three Clauses:** Prolog in Prolog
3. **What Was Replaced?:** search and replace, and then backward
4. **Limit the Depth:** make endless programs end, without touching them
5. **Why?:** every answer with its reasons
6. **Unused Rules:** which rules did nobody ever need?
7. **A Sandbox:** run a stranger's question
8. **Find the Wrong Rule:** a debugger that asks *you* a few questions
9. **Programs from Types:** give it a type, and get the function
10. **Wait Until It's Known:** put off the questions that can't be answered yet

## When you're done

When you want a tool that watches a program, you ask what "running" means for it, and change that.
You read `why` before you reach for a log.

## Where to go deeper

- *The Power of Prolog* (Triska): "Meta-interpreters"
- *The Art of Prolog* (Sterling and Shapiro), chapter 17: interpreters that explain and debug
- *Algorithmic Program Debugging* (Shapiro, 1983): where exercise 08 comes from
- "Theorems for Free!" (Wadler, 1989): what a type can tell you about a function
