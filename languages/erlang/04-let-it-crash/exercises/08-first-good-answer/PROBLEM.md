# Exercise 08: First Good Answer

## What you're learning

In 07, one crash was the end of everything. Here, a crash is normal, and it shouldn't bother anyone.

## The problem

Three mirrors have the same file. On some days, one of them is down, and a request crashes at once. Another
one hangs, and may answer in an hour. The third one is slow, and works. Tomorrow, it may be the other way
around, and you can't know that before you've asked.

Write `first`. It gets a list of functions, and each of them asks one mirror. It returns the first good
answer that anybody can give, as soon as it's there. If all of them crash, it says so.

What you know from 07 still holds: when you have an answer, or nobody wants one any more, nobody goes on
asking. And whoever calls `first` notices nothing of all this, except for the result.

## The interface

```erlang
first(Funs)   % {ok, Value}, or nobody
```

Search for: hedged requests.

## Run the tests

From `languages/erlang/`:

```bash
./check 04/08
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 04/08`.
