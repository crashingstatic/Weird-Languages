You can leave out the process. The special half is a plain function, so 40 questions are a fold, and a new
server is simply the first state again. Messages in another order can't happen in a fold, so they aren't
tested. That's the price.

A generator is hidden state, too. If you seed it once, run 17 depends on everything that came before: how
many runs, how long they were, and whether anybody else has used it. If each run begins with its own number,
then the number *is* the run. You can send it to a colleague, or give the next 1,000 runs to another machine.

What's wrong with the line? After a `take`, everybody stands in `Front`, and `undo` only looks into `Back`.
Your 40 questions don't show that yet, since most of them have nothing to do with it. The next exercise is
about those.

In Haskell, you wrote a second, simple cache and compared the two. Here, "it doesn't crash" was all that you
asked for. To think about: the line may also give wrong answers without a crash. Who would notice, and what
would you have to change?
