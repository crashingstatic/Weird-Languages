A function is a value, so you can send it. It runs in the process that owns the value, between two
messages, and nobody can come in between. It's the last exercise again, for questions that the owner has
never heard of.

An atom belongs to no one. Every thread reads it, calculates on its own, and then tries to put the result
back. If somebody else was faster, the result is useless, and it calculates again. In your version, the
callers don't race. They stand in line.

The price is the line. In Clojure, ten threads calculate at the same time, and a slow function only
makes its own thread slow. Here it keeps everybody waiting. Clojure's agents (06/03) also run one function
after the other, but the caller doesn't get the result.

To think about: whose function is it that runs here? What happens to the cell, and to everybody who waits
for it, if it crashes, never ends, or asks the same cell for its value?
