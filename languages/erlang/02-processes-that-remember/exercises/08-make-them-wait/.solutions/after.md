Whoever asks is waiting already. They sent a question, and nothing happens until the answer comes. So you
make somebody wait by *not answering yet*. Write down who it was, and answer when it's time. You did the
same in Clojure, where you put a promise into the line for everyone who waits.

If the queue says "full" instead, everybody has to know what to do then. They try again, a hundred times a
second, and whoever happens to ask at the right moment gets in. The one who came first may never.

What you've built is back pressure. Nobody tells the fast one to slow down. It only can't go on before it
has an answer, and that comes at the speed of the slow one. In 07/04, a system dies because somebody left
this out.

A shorter solution leaves the messages in the mailbox until there's room, with a guard in `receive`. If
that was yours, you're ahead. It's the topic of the next aspect.

To think about: what happens if somebody who waits for an item is dead by the time one comes?
