A walk can't be paused, but it calls *your* function, and that may take as long as you want. If it waits for
a message, the walk stands still, in the middle of all its calls, and doesn't know it. So any code that
calls you back can be turned into something that you ask for the next value. The order matters: if your
function waits first and then tells you the leaf, the walk is always one leaf ahead.

This needs a process for each walk, because the place where a program is, with all the calls that it must
still return to, belongs to a process. Two places at the same time take two processes. Here they're not
about doing things at once: they take turns, as in exercise 01.

In Python or JavaScript, you'd use `yield`, but only if you can change the walk. This works with any
function that takes another one.

After a `false`, both walks still stand there and wait, for a message that nobody will send. They cost a few
kilobytes each, and nothing in this aspect gets rid of them. Aspect 04 does.

And if the walk itself uses `receive`? Then it could take one of your messages. To think about.
