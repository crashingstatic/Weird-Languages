Nine links are enough. Whoever gets the signal ends with the same reason, and that sends a signal to
everyone who's linked to *that* one. So it runs down the chain, in both directions. Did you link the
first with all the others? That works as well, and then the signal passes through the first.

A process that ends with `normal` has finished its work, and that's no reason for anybody else to stop. So
the signal is ignored. Otherwise no process could ever start a helper that's done before it. If the end
of one *should* be the end of all, say so, and give another reason.

Notice who decides. The one who crashes needs no list of those who depend on it, and nobody has to ask
whether the others are still there. In Java, each of the ten threads would have to look at a flag again
and again, also while it's waiting.

Nine links are fragile, too: if the fifth one ends normally, the chain is cut in two. How would you link
them if they may finish one by one?
