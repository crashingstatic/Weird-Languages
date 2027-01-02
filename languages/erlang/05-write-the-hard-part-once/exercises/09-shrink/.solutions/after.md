Four calls, and you can see it: `take` moves everybody to the front, and `undo` looks only at the back. With
40 calls, nobody would have seen it.

If you accept any failure, the search runs downhill to the bug that's easiest to trigger. You begin with a
rare crash from the night, and end with the one that everyone knows. People call that slippage, and
QuickCheck has it too. What you need is a way to say "the same", and a stack trace gives you one that's good
enough.

There are two things that you can forget. The message can be different each time, so you can't compare the
whole reason. And a call that you needed before may be useless now, because what needed it has gone. So one
round isn't enough.

Leaving out large pieces first is much faster if only a few calls matter. Delta debugging does that, and was
invented for changes in a program: which of these 300 commits broke it?

This works because a run is a list, and trying it again costs nothing. Try that with a server that you have to
restart each time.
