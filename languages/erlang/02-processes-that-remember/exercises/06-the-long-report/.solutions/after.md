In 03, Bob passed a question on to Cat, who was there already. Here nobody is, so the shop hires someone
for this one question. They make the report, send it to the manager, and are gone. A process costs almost
nothing, so one for a single answer is normal.

Two things are easy to get wrong. In the new process, `self()` is the new process. And if the shop waits
for its helper, nothing is gained.

Did you have to do anything about the tea? In Java, the report would walk through a list that grows under
its feet, and you'd copy the list first, or lock it. Here, the helper has its own copy, and even without
that, no list ever changes. "What had been sold when the manager asked" is simply the value of `Items` in
that branch.

You could also have sent the list to the manager, to calculate alone. Then every asker needs to know how.

To think about: the last report in the test never ends, so that helper stays forever. Who would notice?
