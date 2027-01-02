In Java, you'd start the server with a coverage agent. It counts for all requests together, and a request at
a time only works if nobody else is using the server. That's what the familiar way does here, too.

You could ask about *one* request because a request is a process. In a system where threads from a pool
serve everyone, and a request hops from one to the next, there'd be nothing to point at.

And it's cheap. Only the processes that you watch pay for it, and the program runs at full speed for all the
others. That's why people do this in systems with real customers.

`set_on_spawn` follows whoever the request starts. A question to a server that was there before is another
matter: at that moment, the server works for you, and a moment later for somebody else. Erlang has
`seq_trace` for that, which puts a mark on the messages. Other systems do the same with an ID in each
request, and call it distributed tracing.

To think about: what would you have to change to learn what a request did that crashed?
