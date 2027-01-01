Two things were wrong, and each is fine in Prolog.

- **The order.** People say the rule first, and then the exceptions. Here, the first clause that fits
  is the only one. It's as if each clause had a cut, right after its guard.
- **The tests.** `Age >= 65, 8` isn't "if Age is at least 65". It works out `true` or `false`, throws
  that away, and the result is 8. A test only decides something in a guard, or if you claim that
  it's true: `true = Age >= 65`. And then a wrong one stops the program. It never goes on to the next
  clause.

So whatever decides between clauses must be in front of the arrow. Erlang only allows simple tests
there, which can't change anything and can't run forever.
