# Exercise 06: Cut the Rest

## What you're learning

Sometimes you know that there can't be another answer, and Prolog doesn't. It keeps the choice
point, comes back later, and searches for nothing. `!` is called a **cut**, and it means: **stay
with what I've chosen in this predicate.** The rules below this one, and the choices made earlier
in this rule, are forgotten.

Two relatives are often clearer:

- `once(Goal)` takes the first answer to Goal, and forgets the others.
- `( If -> Then ; Else )` does the same with the condition. It takes the first answer to `If` and
  goes on with `Then`, or it goes on with `Else`.

A cut that only saves work is called a *green* cut. If it changes which statements are true, it's
*red*. Prolog can't tell them apart, so you have to.

## The problem

Write two predicates that leave **no choice points** behind:

- `grade(Score, Grade)`: `high` from 90 points, `mid` from 50, and `low` below that.
- `merged(Xs, Ys, Zs)`: Xs and Ys are sorted lists of numbers, and Zs has the items of both, in
  order.

A question with a known score or two known lists must end right after its answer. In `./ask 04/06`
you see the difference: if Prolog is done, it prints a `.` and doesn't wait for your `;`.

Make every cut green. **Each rule must be true on its own**, even if someone deleted all the
others.

## The interface

```prolog
grade(+Score, ?Grade)
merged(+Xs, +Ys, ?Zs)
```

## Hints

- Write the rules without any cuts first, until all answers are right. Then add the cuts.

## Run the tests

From `languages/prolog/`:

```bash
./check 04/06
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 04/06`.

## After it passes

The order of your rules doesn't matter. Take all cuts out, and every answer stays the same.

[.solutions/old-way.pl](.solutions/old-way.pl) is written like `if`, `else if`, `else`. The last
rule says "every score is low", and relies on the rules above it to catch the others. That's how
you read `else if`, and it's how Haskell reads guards: only the first one that fits counts. But
`grade(95, low)` doesn't match the first two rules at all, so it goes straight to the last one. The
answer is yes.
