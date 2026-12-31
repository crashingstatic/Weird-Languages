# Exercise 09: The Shortest Program

## What you're learning

Compilers know tricks, like swapping two registers with three XORs and no temporary. Someone found
each of these by thinking hard, and then typed it into a table. There's another way: a
*superoptimizer* tries every program, from the shortest to longer ones, until one does the job.

In C you need an interpreter, a generator for programs, and a way to test one against the other.
**Here the interpreter is the generator.** Run it with a program that you don't have.

## The problem

A tiny machine has two registers, `a` and `b`. Its state is `regs(A, B)`. An instruction is a
term, and it changes its first register:

| Instruction | Effect |
|---|---|
| `xor(X, Y)` | X becomes X xor Y |
| `add(X, Y)` | X becomes X + Y |
| `sub(X, Y)` | X becomes X - Y |
| `neg(X)` | X becomes -X |

X and Y are `a` or `b`, and they can be the same.

- `run(Program, Regs0, Regs)`: Program is a list of instructions, and it turns Regs0 into Regs.
- `shortest_program(Names, Examples, Program)`: Program uses only instructions whose names are in
  `Names`, and it's right for every example. An example is `Before-After`, with two states. The
  shortest one comes first.

Two examples of a swap are `regs(5, 9)-regs(9, 5)` and `regs(2, 7)-regs(7, 2)`. Ask for the
shortest swap with `[xor]`. Then ask with `[add, sub, neg]`.

## The interface

```prolog
run(?Program, +Regs0, ?Regs)
shortest_program(+Names, +Examples, -Program)
```

`shortest_program` never ends if there's no such program. It uses `shortest` from 04/08.

## Hints

- In `is`, XOR is written `A xor B`.
- One predicate can say what `a` and `b` are in a state, and another what the state is after one
  of them changed.
- If the list of names is filled in *after* the program ran, you try many programs for nothing.

## Run the tests

From `languages/prolog/`:

```bash
./check 04/09
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 04/09`.

## After it passes

Nobody told the program what XOR is good for. It runs programs, and you asked it for one.

[.solutions/old-way.pl](.solutions/old-way.pl) knows the famous trick, and uses it. It's the right
answer to a question that somebody has already solved. With other instructions, or for another
task, it needs a new programmer.

With only `add` and `sub`, no program can swap the registers, however long it is. Your search will
never tell you. It can only show that there's none with up to 5 instructions, or 6. To know it for
all of them you need an argument about the instructions. (Each program computes a 2×2 matrix.
These instructions can double its determinant or make it 0, but they can't make it negative. For a
swap it's -1.)
