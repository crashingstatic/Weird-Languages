You didn't write a check and then a lookup. You said what an order looks like, and that's both.
Every name in it got its value on the way.

- `own_order` says Who twice. Both must be the same, so there's nothing left to compare.
- In `must_be`, Number already has a value. So it isn't a hole any more, but a demand.
- None of them has an `else`. An unpaid order doesn't fit {paid, How}, and the program stops
  there, with the order in the message. The next line never sees a wrong value.
