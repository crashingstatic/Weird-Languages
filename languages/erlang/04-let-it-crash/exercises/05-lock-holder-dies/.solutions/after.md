`after`, like `finally`, is a promise that the holder makes. A dead holder keeps no promises. So the lock
doesn't rely on it. It watches, and it's told at once, by someone who can't die with the holder: the
system itself. That's why there's no number to choose.

Did you notice that there's no list of those who wait? Whoever wants to come in has sent a message. While
the lock is held, nobody reads it, so it stays in the mailbox, in the right order. If Bob is dead by the
time it's his turn, `monitor` says `noproc` immediately, and the next one is let in.

And the lock forgets Ann when she leaves. Otherwise, her death an hour later would free a lock that
Bob is holding.

Between two machines, the same code works, and one thing changes: if the connection breaks, you also get a
`'DOWN'`, and the holder may still be alive. Then there are two holders. That's for aspect 08.
