Most people kill something, and are happy when it comes back. But that isn't the promise. Ann has paid twice,
and everybody is there again. It only happens between two particular lines, which nobody hits by accident. So
count the steps, and try all of them.

It's cheap, because a kill here ends a process and not your test. Each run takes a few milliseconds.

Did you guess right? Look at what the two systems that hold have in common. Each has one moment, a single
write, where everything changes at once. Before it, nothing has happened, and after it, they can see that it
has. The lock and the early `ok` have two such moments, and something can die between them.

When it says `holds`, this is what you know: no single kill, at a step that somebody has marked, does any harm
if everything happens in this order. You know nothing about two kills, about another order, or about a place
where the system should have called `Step()` and didn't. Which of these would you look at next?

Your relay (05/10) has such places, too. Who finds out if a connection dies after a message has arrived, and
before the others have got it?
