Slowloris sends a line, waits for a while, and sends another one. If the timeout belongs to each read, as it
does for sockets in C and Java, it starts again every time, and the request never ends. With a few hundred
such connections, there are none left for anybody else. Each read was on time. Nobody had asked about the
whole.

Your alarm rings at a certain moment, however the time until then is used up.

In most libraries, a timeout is a duration, and it belongs to one operation. If yours has five steps of
"at most 10 seconds", it takes at most 50. Passing the moment on, and not the duration, is called
deadline propagation. Go's `context` does that.

The alarm is one message among others, and that's why `read` is so simple: it waits for the next line *or*
the end, whichever comes first. And since the clock is an argument, the test could let 18 seconds pass
without waiting for any of them.

Did the last question surprise you? A reminder can already be in the mailbox when you cancel it. It's
the late answer from 05 again.
