There's no error handling in here. A command that crashes takes its own client down, and the system closes
the socket, because its owner is gone. A command that never ends blocks one client.

An event loop can catch the crash. But an endless command holds the only process that there is, and nothing
that you write into the loop helps against it.

The links say who dies with whom. Whoever talks to a client and whoever listens to them are linked, since
one is useless without the other. The room only watches the clients, so that it can forget those who have
left. And what if the room itself dies? Then the relay is gone, and nobody starts it again. That's aspect 06.

**Why not `binary_to_term`?** Whoever sends the bytes decides what you build from them. A new atom stays in
memory forever, and after about a million, the whole system ends. The option `safe` refuses new atoms, but
50,000 bytes can still unpack to 50 million. So you define what may arrive, as `frames` does, and everything
else is an error.

One danger is left. Whoever sends faster than you can work fills the mailbox of their process. That's 07/04.
