An item moves because somebody asked for it, and not because it's ready. So no mailbox ever has more than one
message, and the slowest stage sets the pace for all of them. Nobody had to find out which one that is. If
it's another one tomorrow, it still works.

There's no queue, and no number for its size. The familiar repair is a limit for each mailbox, and then you
choose a number for every stage, wait for room, and wake the right one up. That works as well. Here, the
request for the next item *is* the signal that there's room.

If everyone only asked when they're asked themselves, there would be one item in the whole pipeline. That's
why a stage gets its next item and works on it right away, and waits afterward.

GenStage, a library for Elixir, is built like this, and so are Java's reactive streams, where the one who
receives says how many items it can take. In both, demand goes up, and data comes down.

But what if the work comes from customers? You can't ask them to come later. That's the next exercise.
