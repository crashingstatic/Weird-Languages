# Exercise 05: Neither Won Nor Lost

## What you're learning

When do you win a game? If you can make a move after which your opponent can't win. Whoever can't
move loses. That's the whole theory of such games.

Now look at a game in which you can go back and forth. To know if you win at `a`, you ask about
`b`, and to know that, you ask about `a`. `win(a)` is true if it isn't. A boolean can't hold the
answer.

**Prolog's tables have a third answer**: *undefined*, for a question that depends on its own "no".
For that, they need their own kind of `\+`. Search for: SWI-Prolog well-founded semantics, tnot.

## The problem

Write two predicates:

- `win(Game, Position)`: whoever's turn it is at Position can force a win.
- `outcome(Game, Position, Outcome)`: Outcome is `won`, `lost` or `draw`, for the player whose
  turn it is.

The games are in the starter, and so is a helper: `truth(Goal, Truth)` asks Goal once, and Truth
is `yes`, `no` or `undefined`.

## The interface

```prolog
win(+Game, +Position)
outcome(+Game, +Position, -Outcome)
```

## Hints

- `tnot` only works for a tabled predicate, and everything in the goal has to be known when it's
  called.
- In `./ask`, Prolog marks an undefined answer with "% WFS residual program", and shows what it
  depends on.

## Run the tests

From `languages/prolog/`:

```bash
./check 08/05
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 08/05`.

## After it passes

Three outcomes, and you only described one of them. The other two are what "no" and "it goes around
in a circle" mean. (`Unsure` in your Haskell solver meant "split it, and look again". *Undefined* is
final. There's nothing left to look at.)

[.solutions/old-way.pl](.solutions/old-way.pl) is a minimax function with the usual fix for
circles: remember the positions on the way, and don't go there again. It ends. But it has turned
"nobody can force it" into "you may not repeat a position", which is another game, and it can only
return true or false.
