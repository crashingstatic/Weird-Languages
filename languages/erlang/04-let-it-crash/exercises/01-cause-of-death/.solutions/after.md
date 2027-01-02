The reason is an ordinary value. Whoever ends normally leaves `normal`, and a crash leaves what went wrong
together with the stack. So the one who's told can decide with a pattern, as with any other message. You
didn't need `try`, and the other process didn't need to know that it was being watched.

`noproc` is the odd one. It doesn't mean that all went well, and it doesn't mean that it crashed. You came
too late, and nobody in the system remembers. That's why the exercises from now on monitor a process
when they start it, and not when they begin to wonder.

If you wrote `demonitor(Ref)` without `flush`, there's a gap. The process may end just before that
line, and then the message is in your mailbox already. Nobody will ever read it.

In Java, you can ask a dead thread for its state, and the answer is `TERMINATED`. Why it ended is a
question for the log.
