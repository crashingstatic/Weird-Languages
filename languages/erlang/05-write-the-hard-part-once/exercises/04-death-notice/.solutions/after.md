There's no number in this code, because none would be right. You don't guess from silence. You wait for one of
two messages, and the system makes sure that one of them comes.

A timeout is still useful, but for another question: how long is the answer worth waiting for? Only the caller
knows that, and "the server is dead" isn't what it tells you. In a system with many parts, timeouts also add
up. If each part waits for five seconds before it notices, the last one in the row has given up long ago.

`gen_server:call` does the same as your `ask`, and has the five seconds on top. If the server dies, the caller
crashes, too, unless it does something about it. That's the next exercise's subject.

Without `flush`, a notice can already be in the mailbox when you stop watching. Then it stays there, and some
other `receive` finds it an hour later.

This only holds on one machine. Between two, "dead" and "the cable is loose" look the same. That's aspect 08.
