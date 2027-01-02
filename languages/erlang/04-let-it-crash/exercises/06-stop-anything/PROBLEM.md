# Exercise 06: Stop Anything

## What you're learning

You ran a function in a process of its own, and waited for the end. What if there's no end?

## Notation

```erlang
exit(Pid, Reason)   % sends an exit signal to Pid, as if something linked to it had ended
```

So `exit(Reason)` ends the process that calls it, and `exit(Pid, Reason)` is for somebody else.

## The problem

A web page shows a diagram that somebody else's code draws. Usually that takes 5 milliseconds. For some
data, it never ends. You'd like to show the page without the diagram then.

This is how you'd wait in Java:

```java
Future<Image> future = pool.submit(() -> draw(data));
try {
    return future.get(50, MILLISECONDS);
} catch (TimeoutException e) {
    future.cancel(true);
    return null;
}
```

Your page is shown, and `draw` goes on. `cancel` only sets a flag, and somebody else's code doesn't look at
it. After a day, 300 threads are drawing diagrams for nobody, and the machine is busy. `Thread.stop` once
ended a thread from outside. But the thread may have been halfway through changing something that others
use, so it was deprecated in 1998, and doesn't work any more.

Write a function that runs another one for at most `Ms` milliseconds. When it returns, **the other one
isn't running any more**, no matter what it was doing, and no matter whether it likes that.

Afterward, your mailbox is as it was before.

## The interface

```erlang
run(Fun, Ms)   % {ok, Value}, {crashed, Why} as in exercise 03, or too_long
```

`Fun` may start other processes, too. Leave those for exercise 10.

Search for: `exit/2`, and its special reasons.

## Run the tests

From `languages/erlang/`:

```bash
./check 04/06
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 04/06`.
