# Exercise 06: Labels Before They Exist

## What you're learning

An assembler turns `jump end` into `jump 7`. The trouble is that it reads the jump first, and
finds out where `end` is later. So the usual assembler reads the program twice, or keeps a list of
instructions to fix when it knows more.

You can skip all of that. **Write the instruction now, with a hole for the address.** When you get
to the label, the hole gets filled, wherever it is.

## The problem

A program is a list of lines, `Label-Instruction`. A line without a label has `none`. The address
of a line is its position, and the first one is 0. The code is the same list without labels, and
with addresses in the jumps:

```
Program                          Code
[none-jump_if_zero(end),         [jump_if_zero(3),
 top-add(1),                      add(1),
 none-jump(top),                  jump(1),
 end-nop]                         nop]
```

Write `assemble(Program, Code)`. There are four instructions: `nop`, `add(N)`, `jump(Label)` and
`jump_if_zero(Label)`. A program with a jump to a label that doesn't exist has no code.

Then give it the code and ask for the program. **You've also written the disassembler.** It
invents a hole for each label, and gives the jump and its target the same one.

There must be exactly one answer in each direction, and then the search must end.

## The interface

```prolog
assemble(?Program, ?Code)   % Program or Code must be known
```

## Hints

- Program, code and list of labels all have the same length. `same_length(Xs, Ys)` from the
  library says that, and gives you lists of holes.
- `nth0(Position, List, X)` from the library also runs in both directions.
- What's in the list of labels when you read the first jump? Does it matter?

## Run the tests

From `languages/prolog/`:

```bash
./check 03/06
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 03/06`.

## After it passes

The list of all labels goes into every step, although it's empty when you start. No step waits for
it, and no step comes back to fix anything.

[.solutions/old-way.pl](.solutions/old-way.pl) does it in two passes, as in every compiler course.
It gives the same code. It even finds the program again. But it builds its table of labels from
the program, so when the program is the unknown, there's nothing to say how long it can be. It
looks for longer and longer ones, forever.
