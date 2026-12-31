# Exercise 02: Three Clauses

## What you're learning

Chapter 4 of SICP has an interpreter for Lisp, written in Lisp. It's one of the most famous
programs in computer science, and it fills about ten pages.

Prolog's rules are data too. `clause(Head, Body)` finds a rule, and gives you its body as a term.
A fact has the body `true`, and several conditions are joined by commas: `(A, B)`. So the
interpreter needs to say **when a goal is true**:

- `true` is true.
- `(A, B)` is true if A is true and B is true.
- Any other goal is true if there's a rule for it, and the body of that rule is true.

That's everything. It's called a **meta-interpreter**. Unification and backtracking come from the
Prolog that you write it in.

## The problem

Fill in the interpreter. The last rule, for built-in goals like `X > 3`, is given. They have no
rules that you could look up.

The programs that you'll run with it are in [programs.pl](programs.pl). They're ordinary rules, in
a module that's called `programs`. A module is a separate room for predicates, so your
interpreter's own rules don't get mixed up with them.

**From here on, each exercise changes a line or two in this program**, and you get something that
other languages need a debugger, a profiler or a virtual machine for.

## The interface

```prolog
solve(+Module, ?Goal)

rule(+Module, +Goal, -Body)     % given. You'll import these two later.
built_in(?Goal)
```

## Hints

- Write the three sentences above as three rules, in the same order.

## Run the tests

From `languages/prolog/`:

```bash
./check 07/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 07/02`.
