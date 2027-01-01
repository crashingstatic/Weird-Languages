# Exercise 05: Why?

## What you're learning

A program says that the printer in the hallway can lead to the payroll. Nobody believes it, and
you need to say why.

In Java you'd turn on logging, and get everything that the program *tried*: four hundred lines,
most of them about things that led nowhere. What you wanted was the reasons. They're gone, because
a call returns a value and forgets how it got there.

**A proof is a tree, and your interpreter is walking through it.** It only needs to keep what it
sees.

## The problem

Write two predicates:

- `why(Module, Goal, Proof)`: Goal is true, and Proof says why. A Proof is
  `because(Goal, Proofs)`, with one proof for each condition of the rule that was used, in the
  same order. Facts and built-in goals need no reason, so their list is empty.
- `rests_on(Proof, Goal)`: Goal is a fact, or a built-in goal, somewhere in Proof.

```
?- why(programs, step(printer, mail), Proof).
Proof = because(step(printer, mail),
                [because(connected(printer, mail), []),
                 because(runs(mail, oldmail), []),
                 because(flawed(oldmail), [])]).
```

[programs.pl](programs.pl) has the network from 01/10, with simpler rules: a password only works
from the machine that it's stored on. For a large proof, `print_term(Proof, [])` prints it as a
tree.

## The interface

```prolog
why(+Module, ?Goal, -Proof)
rests_on(+Proof, ?Goal)
```

`rule` and `built_in` come from 07/02.

## Hints

- You need one predicate for the proof of a goal, and one for the list of proofs of a whole body.

## Run the tests

From `languages/prolog/`:

```bash
./check 07/05
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 07/05`.

## After it passes

You added one argument. Nothing in the network program knows about it, and you can ask "why" of
every program in this course.

[.solutions/old-way.pl](.solutions/old-way.pl) writes down each goal when it's called. The right
steps are in there. So are all the steps that were tried and given up, and nothing says which is
which. When Prolog goes back, it takes back everything that was filled in, so **an argument only
ever holds the reasons that worked**. A log can't be taken back.
