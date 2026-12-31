# Exercise 06: Circuits Backward

## What you're learning

A logic gate is a small table. An AND gate has four rows, and you can write each one as a fact:

```prolog
and_gate(0, 0, 0).      % inputs 0 and 0, output 0
```

A chip is a set of gates with wires between them. **A wire is a variable that appears in two
places.** So the circuit diagram is already a program.

What would it take to run a chip backward? In C you'd have to try all the inputs. Work out what
happens here before you run it.

## The problem

1. Write the tables for `and_gate`, `or_gate` and `xor_gate`. (XOR is 1 if exactly one input is
   1.)
2. Wire up a full adder. It adds two bits and a carry from the right, and gives a sum bit and a
   carry to the left:

   ```
   A ──┬─ XOR ── X ──┬─ XOR ── Sum
   B ──┘             │
   CarryIn ──────────┘
   CarryOut = (A AND B) OR (X AND CarryIn)
   ```

3. Chain two of them in `add/3`, which adds numbers of two bits. `bits(1, 0)` is 2. The result has
   three bits: `bits(1, 0, 1)` is 5.

Now give `add` the *sum* and one input. You've built subtraction, without a single new gate.

## The interface

```prolog
and_gate(?A, ?B, ?Out)      % and or_gate/3, xor_gate/3
full_adder(?A, ?B, ?CarryIn, ?Sum, ?CarryOut)
add(?bits(A1, A0), ?bits(B1, B0), ?bits(Carry, S1, S0))    % A1 is worth 2, and A0 is worth 1
```

## Run the tests

From `languages/prolog/`:

```bash
./check 02/06
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 02/06`.

## After it passes

You described which wires are connected, and not which way the signal flows. So it flows either
way.

This isn't a toy idea. Tools that check chips also describe the circuit and then search for
inputs, with a far better search than this one. [.solutions/old-way.pl](.solutions/old-way.pl)
calculates each output from its inputs, as a simulator does. It's correct, and it can only answer
the question that it was built for.
