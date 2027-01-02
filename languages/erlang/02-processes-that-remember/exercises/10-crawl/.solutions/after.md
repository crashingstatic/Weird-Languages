"Nothing is left to do" isn't enough: somebody may still be busy, and about to bring ten more items. We're
done when nothing is left *and nobody is working*.

In Haskell, any worker could check both at once, in a transaction. Here, no worker can know the second
part. But someone can: whoever gave out the work, and gets all the reports. It counts what it has given out
and what came back. Nobody has to be asked, and nothing can change behind its back, since every change is a
message to itself.

That's how most things are settled in Erlang. Don't look for a way to see everyone's state. Find the one
process that hears about everything, and let it decide.

Did you start N workers that fetch their work? That's fine too, if they don't go home when they find
nothing. But a process that's only there for one item is simpler. It can't be idle, and it ends by itself.

Everything here depends on one assumption: `Work` always returns. If it crashes, no report comes, and you
wait forever. You'll see how to hear about that in aspect 04.
