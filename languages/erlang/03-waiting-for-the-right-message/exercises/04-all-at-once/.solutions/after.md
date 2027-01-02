The functions run at the same time, and you wait for them one by one. That isn't slower: while you wait for
the first, the others go on, and their results are in your mailbox when you get there. Waiting for all of
them takes as long as the slowest, in whatever order you do it. So you choose the order that you need, and
nothing has to be numbered or sorted.

A pool with as many workers as there are cores is a good habit, where a thread costs a megabyte and has
something to calculate. These functions mostly wait. With four workers, 200 parts need 50 rounds. And if
one part waits for another that hasn't started yet, the pool stands still forever.

Processes cost about 2.7 KB. So you ask for as many as you have things to do, and not for as many as the
machine can take. When that's too many for somebody else, such as the server that you ask, it's another
question, and 07/04 is about it.
