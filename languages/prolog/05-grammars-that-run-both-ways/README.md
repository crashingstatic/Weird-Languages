# Aspect 05: Grammars That Run Both Ways

## What this teaches

A grammar says which texts there are, and what each one means. That's a relation, so you can ask
from both sides: what does this text mean? How do I write that? And what could come next, after
half a line?

## Why it matters

In the Haskell module, the parser and the printer were two programs, and a law checked that they
agree. Here they're one, and the same rules also complete what you've typed.

Two programs that read the same text differently are also a security hole. In exercise 07 you'll
ask for the shortest address on which a filter and a browser disagree. In exercise 08 you'll read
machine code from the wrong byte, and find instructions that nobody wrote.

## SICP mapping

Section 4.3.2, "Parsing Natural Language". SICP does it with its nondeterministic evaluator, and
only in one direction.

## Prerequisites

Aspects 01 to 04.

## Vocabulary introduced

- **DCG** (definite clause grammar), `-->`: a rule for a piece of text
- `phrase/2`, `phrase/3`: ask a grammar about a whole text, or about the start of one
- `{ Goal }`: an ordinary condition inside a grammar rule
- `` `text` ``: a list of character codes. `0'a` is the code of one character.
- `atom_codes/2`: between a name and its codes
- `name//1`: a grammar rule with one argument. The two slashes are for the two lists that `-->`
  adds.
- **Left recursion**: a rule that starts by looking for itself
- `var/1`, `nonvar/1`: is this still a hole?

## Exercises

1. **A First Grammar:** list every greeting
2. **Under the Arrow:** what `-->` stands for
3. **Names and Numbers:** real text, one character at a time
4. **Finish My Sentence:** autocomplete, without writing any
5. **Print with the Same Rules:** a printer that never stops, and why
6. **Minus Goes Left:** 8 - 3 - 2 is 3
7. **Two Readings:** the shortest address that fools a checker
8. **An Assembler, and Back:** and the instructions hidden in between
9. **Message Notation:** read and print `{Na, A}pk(B)`
10. **Protocol Files:** a whole file, and the line with the mistake

## When you're done

When you need a parser, you write down the grammar and get the printer as well. When two programs
read the same input, you ask where they disagree.

## Where to go deeper

- *The Power of Prolog* (Triska): "Definite Clause Grammars"
- "Definite Clause Grammars for Language Analysis" (Pereira and Warren, 1980)
- "The Geometry of Innocent Flesh on the Bone" (Shacham, 2007): what an attacker does with hidden
  instructions
- "Security Applications of Formal Language Theory" (Sassaman, Patterson, Bratus and Locasto,
  2013): why parsers that disagree are a security problem
