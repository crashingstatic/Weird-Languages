If an account waits for the other one while it pays, two of them can wait for each other, and both are
careful and correct. Erlang doesn't protect you from that. Nothing crashes, and nobody answers.

So no account ever waits. Ann takes the money out, sends it off, and is ready for the next message. That has
a consequence: for a moment, the money is in neither account, and Ann doesn't know how it will end. She
can't spend it again, and she must keep its place free, because it might come back. This is the heart of
two-phase commit: first reserve, and then decide. Who decides? Bob, and nobody else, since he's the last
one who can say no.

A transaction in Clojure or Haskell has no such moment. The price is that one machine must see all accounts
at once. Here, Bob could be in another country, and not a line would change. But then he could also be gone,
with Ann's money on its way.

To think about: somebody adds up all balances while payments are running. In Clojure's 06/06, the sum was
always right. What could you still promise here?
