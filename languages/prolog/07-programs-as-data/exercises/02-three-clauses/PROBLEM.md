# Exercise 02: Three Clauses

## What you're learning

In aspect 08 of the Clojure module you wrote an interpreter for a small Lisp. It took ten exercises:
environments, `let`, function calls, closures. An interpreter for Prolog in Prolog takes three
clauses. It's called a **meta-interpreter**.

Prolog's rules are data too. `clause(Head, Body)` finds a rule, and gives you its body as a term.
A fact has the body `true`, and several conditions are joined by commas: `(A, B)`. So you only have
to say **when a goal is true**. `true` is. When is `(A, B)`? And when is a goal true that isn't
built in?

**A question to think about:** where's the environment in this one?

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

## Run the tests

From `languages/prolog/`:

```bash
./check 07/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 07/02`.
