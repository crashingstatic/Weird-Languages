Your half has no `spawn`, no `receive` and no pid. It's a function from a question and a state to an answer
and a new state, and you could have written it in aspect 01. Nothing in it can wait forever, and nothing
depends on who was faster. All of that is in the other half, and there it's the same for every server.

This split is the idea behind this whole aspect. What you add to the general half, every server gets. And
what's in the special half, you can test without any process.

Did you keep a list of the numbers that are out? Then you have two lists that must always agree. A number is
out if it's below the next one and hasn't come back, so that list follows from the others.

In Clojure, you wrote functions from a state to a state for `swap!`, and in Haskell's 06/04, you built a
`State` type from functions like `handle`. It's the same function in all three. What's different is who holds
the state between two calls.
