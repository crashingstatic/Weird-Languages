A worker that catches its own errors can only repair what it notices. If it's killed, there's nobody inside
who could catch anything. And if it does catch something, it goes on in a process whose state nobody has
checked. Whoever starts something again has to be outside of it, and has to be simpler.

Yours does very little: it hears that somebody has ended, and starts a function. It doesn't know what these
functions do, and it doesn't ask why they've ended. So there isn't much in it that could go wrong.

Did you wait for the second inside of the loop? Then the supervisor is deaf while it waits, and the next
one that dies has to wait for two. A process that's responsible for others should never wait for a single
thing.

The real one has no pause. It starts the child again at once, and if that happens too often, it does
something else. That's exercise 06.
