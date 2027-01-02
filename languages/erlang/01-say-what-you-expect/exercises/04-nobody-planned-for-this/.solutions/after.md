It takes no code at all. You said what an entry looks like, and didn't mention anything else. So
anything else stops the program on the spot, and the message shows the entry.

The familiar reflex is a default branch that logs the problem and goes on. Then the program doesn't
crash, and the customer sees a balance that nobody has calculated. Someone may read the log in a
week.

"But now the whole bank stops!" In Erlang, it doesn't. Only the process that asked for this balance
does. That's what the next aspects are about.
