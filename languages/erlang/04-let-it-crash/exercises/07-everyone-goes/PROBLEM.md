# Exercise 07: Everyone Goes

## What you're learning

You can stop one process that you started yourself. Now there are ten, and it isn't always you who finds
out first that something is wrong.

## The problem

A trip needs a flight, a hotel, a car and seven other things. Ten processes look for them at the same
time, and each takes a while. If there's no flight, nobody needs the other nine answers.

In most programs, the other nine go on. Somebody collects ten results, finds an error among them, and
returns it. Meanwhile, nine threads search for hotels, and keep connections open that others could use.
It's worse if the customer closes the page. Then the one who would collect the results is gone, and all
ten work for nobody.

Write `all`. It runs `Fun` for each item, all at the same time, and returns the results in the order of
the items. If one of them fails, that's the answer, and it comes at once: even if the first one needs
another hour.

**Nobody works on something that no one wants any more.** That's true if one of the ten crashes, and it's
true if whoever called `all` is killed.

Whoever calls `all` must survive a crash of `Fun`. And they may have links and mail of their own. Leave
those alone.

## The interface

```erlang
all(Fun, Items)   % {ok, Results}, or {failed, Why}: the reason of the first crash, without the stack
```

Search for: structured concurrency, `spawn_link`.

## Run the tests

From `languages/erlang/`:

```bash
./check 04/07
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 04/07`.
