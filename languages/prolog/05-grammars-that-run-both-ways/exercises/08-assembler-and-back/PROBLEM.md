# Exercise 08: An Assembler, and Back

## What you're learning

A program in machine code is a list of bytes, and nothing marks where an instruction begins. On
x86, `B8` means "put the next four bytes into register eax". So if you start reading one byte
later, you're in the middle of that number, and **the number is read as instructions too.**
Attackers use this to find code in a program that nobody ever wrote.

A disassembler in C is a `switch` on the first byte. An assembler is another `switch`, the other
way around.

## The problem

Write a grammar for these six instructions. The items are bytes, which are numbers from 0 to 255.
`0xB8` is how you write a hexadecimal number.

| Bytes | Instruction | What it does |
|-------|---------|---|
| `90` | `nop` | nothing |
| `C3` | `ret` | returns to the caller |
| `EB n` | `jump(N)` | skips N bytes |
| `B0 n` | `mov(al, N)` | puts N into al, the lowest byte of eax |
| `04 n` | `add(al, N)` | adds N to al |
| `B8 a b c d` | `mov(eax, [A, B, C, D])` | puts four bytes into eax |

- `program(Instructions)`: a grammar rule for a list of instructions.
- `starting_at(Offset, Bytes, Instructions)`: skip the first Offset bytes, and read the rest as a
  program.

Then find out what's hidden in `[0xB8, 0xB0, 7, 0x90, 0x90, 0xC3]` if you start at byte 1. Prolog
prints numbers in decimal, so `0xB0` comes back as 176.

Now write the question that an attacker asks:

- `hides(Program, Hidden)`: if you read the bytes of Program from byte 1 on, you get Hidden.

Which four bytes must you put into eax, so that `[mov(eax, Four), ret]` hides
`[mov(al, 5), jump(1), ret]`? And which programs hide nothing but a `ret`? Both searches have to
end.

## The interface

```prolog
program(?Instructions)      % a grammar rule. Instructions or the bytes must be known.
starting_at(+Offset, ?Bytes, ?Instructions)
hides(?Program, +Hidden)
```

## Hints

- If a search never ends: what's known at the moment when it starts?

## Run the tests

From `languages/prolog/`:

```bash
./check 05/08
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 05/08`.

## After it passes

`hides` has one list of bytes, and two readings of it. Neither direction is "assemble" or
"disassemble". You know a bit of the bytes and a bit of the program, and the grammar fills in the
rest.

[.solutions/old-way.pl](.solutions/old-way.pl) looks at each byte and decides, like the `switch`.
It's a fine disassembler. Without a byte to look at, it has nothing to decide.
