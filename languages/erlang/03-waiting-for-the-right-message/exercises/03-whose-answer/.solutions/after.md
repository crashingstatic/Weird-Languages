The city isn't enough to tell two answers apart, because she asks about Paris twice. Neither is her own
address: both answers go to her. What's different is the *question*, so each one gets its own name, and
the answer carries it back. Nearly every protocol does this. DNS has an id in each packet, and HTTP/2 a
stream number.

In Erlang, this takes two lines, because `answer` only has to say which name it's waiting for. All others
stay in the mailbox until somebody asks for them.

What you've built is Clojure's `promise` (06/08): `ask` gives you something that will have a value, and
`answer` waits for it. In this module, you never need more than a message and a reference for that.

There's one difference. Call `answer` twice for the same question, and see what happens.
