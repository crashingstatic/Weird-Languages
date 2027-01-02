# Exercise 06: Two Bosses

## What you're learning

In exercise 02, nobody could be replaced as long as the connection was cut. Here, we do it anyway.

## The problem

Only the boss may write to the store. Whoever wants to be the boss goes to an office, and gets a permit. The
office never refuses: if the last boss is silent, somebody has to take over.

But the last boss wasn't dead. Its machine was asleep, with a permit in its memory, and with a message to the
store that was nearly finished. Now it wakes up, and nobody has told it anything.

The office and the store are on different machines, and **never hear from each other**. So both are plain
functions from a state to a state. The permit is the only thing that gets from one to the other.

As long as the new boss hasn't written anything, the store can't know about it. But once it has accepted
something from one boss, it must turn away all who were the boss earlier.

What is a permit?

## The interface

```erlang
office()                     % an office that hasn't given out any permits
become_boss(Office)          % {Permit, Office}

store()                      % a store in which nothing was written
write(Permit, Value, Store)  % {ok, Store} or {not_boss, Store}
read(Store)                  % what was written last, or none
```

Search for: fencing token.

## Run the tests

From `languages/erlang/`:

```bash
./check 08/06
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 08/06`.
