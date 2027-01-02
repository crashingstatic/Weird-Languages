Clojure's agents take their messages in order, and so do actors in most other systems. Then a stop is the
10,001st message, and has to wait for its turn. Queues inside the worker don't help, because what's urgent
is still out there in the mailbox.

Here, you ask the mailbox three questions, and the last one may wait. A `stop` that arrives during a job
is found right after it, wherever it is.

It has a price. To see that there's no `stop`, the worker must look at every message. With 10,000 of them,
that's 10,000 looks for each job. If a mailbox gets that long regularly, take everything out into two
lists of your own first, and then work on those. Or ask why so much is waiting, which is aspect 07.

Since OTP 28, a process can also hand out a special address for priority messages, which are put in front of
the others. Look for "priority messages" in the reference manual, and for its warnings.

To think about: the current job takes three hours. Can you stop that, too?
