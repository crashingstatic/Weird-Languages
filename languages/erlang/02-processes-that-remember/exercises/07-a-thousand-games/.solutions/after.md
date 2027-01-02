A game isn't an entry in somebody's table. It's a process, and its state is where it happens to be. If it
thinks forever, it only blocks itself. You didn't need a promise from anyone, and the rules contain nothing
about waiting, threads or callbacks.

The hall is an address book. It passes the move on, and never waits for a game. If it did, one endless game
would be enough to close it, and you'd have all those processes for nothing.

A process takes about 3 kilobytes, and 100,000 of them start in less than a second. The system interrupts
each after a while and lets the next one run, even in the middle of an endless calculation. Goroutines and
Java's virtual threads are cheap, too. Aspect 04 is about what they can't do.

Ten moves in the same game still wait for each other. That's right, too: they're about the same thing. So
the question is where the lines in your problem are. Each line gets a process.
