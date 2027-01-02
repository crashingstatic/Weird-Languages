# Exercise 09: Two Walks at Once

## What you're learning

A function that you call runs until it's finished. That's usually what you want. Here, you have two of
them, and need a bit of this one, and then a bit of that one.

## The problem

A **walk** visits the leaves of a tree, from left to right. It's a function that somebody else has written.
You give it a function, and it calls that for each leaf:

```erlang
Walk(fun(Leaf) -> io:format("~p~n", [Leaf]) end)
```

Once it has visited all leaves, it returns. It has no pause button, and it isn't interested in what your
function returns. You don't know how the tree looks, and can't ask.

You're given two walks. Do they meet the same leaves, in the same order?

The trees may be huge. They're files on a slow disk, and some are so large that nobody has ever seen the
end. If the third leaves differ, then the answer is no, and **neither walk may go on to a fourth one**.

In Haskell, a walk would simply return a lazy list (03/01). These two have been written in Erlang, and
return when they're done.

## The interface

```erlang
same(WalkA, WalkB)   % true or false
```

Search for: same-fringe problem, coroutine.

## Run the tests

From `languages/erlang/`:

```bash
./check 02/09
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 02/09`. There,
`walk([a, [b, c]])` makes a walk.
