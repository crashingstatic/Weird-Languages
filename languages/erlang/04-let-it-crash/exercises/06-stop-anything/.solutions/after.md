The line that stops it is `exit(Pid, kill)`. In Java, there's nothing like it. Why is it safe here?
Because the process that you kill has shared nothing. Its data goes with it, and nobody else can have seen
it half-changed. Java's `Thread.stop` was given up for exactly that reason.

Any other reason is a request. A process that traps exits gets it as a message, and may ignore it. Good
programs use that to clean up, and supervisors ask in this way first. For code that you don't know, only
`kill` is certain.

If you return right after `exit(Pid, kill)`, two things are left: a `'DOWN'` in your mailbox, and a
process that may have a few microseconds to live. Waiting for the last message solves both.

Haskell's `timeout` stops a thread from outside, too, since most of its data never changes. But it arrives
as an exception, and code that catches every exception goes on.

One thing isn't solved. If somebody kills *you* while you wait, nobody is there to stop the function.
