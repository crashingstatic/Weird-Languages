The reason can be any value, so it can carry the result. `exit({result, 42})` isn't an emergency. It's
simply the last thing that this process says.

That makes two cases into one. However it ends, there's exactly one message, and it always comes: also if
the process is killed, or runs out of memory. Nobody has to wait for "the answer, or else the bad news".

But the same place now holds your values and everyone else's crashes. Without a wrapper, a function that
returns `{badarg, []}` looks like one that crashed. Haskell's `Either` would have made you choose a
constructor. Here, you have to think of it.

The tools that run the tests in this course work this way, too. Look at `start` and `collect` in
`course/lab.erl`.
