# Exercise 05: The Lock Holder Dies

## What you're learning

Sometimes only one may do something at a time, such as writing to a file. What if it's that one who dies?

## Notation

```erlang
try print_all(File)
after file:close(File)   % in any case, also if print_all crashes
end
```

The result is that of `print_all`. If it crashes, so does this, once the file is closed.

## The problem

In Java, this is how you hold a lock:

```java
lock.lock();
try { write(file); } finally { lock.unlock(); }
```

It works as long as the thread lives. If the lock belongs to several machines, and the one that holds it
loses power, no `finally` runs. So such locks expire, say after 30 seconds. And then somebody has to
answer two questions:

- Why does everyone wait for 30 seconds, although the holder has been gone for 29?
- What happens if the work takes 31 seconds this time, and somebody else begins?

There's no good number.

Write a lock that has no number. It's free at the moment when its holder is gone, for whatever reason:
done, crashed or killed. And as long as the holder is there, nobody else gets in, however long it takes.

Nobody may lose their turn because of somebody else. People can also die while they're waiting, or long
after they've left.

## The interface

```erlang
new()             % a new lock, which nobody holds
with(Lock, Fun)   % waits until this process gets the lock, runs Fun, and returns what it returned
```

If `Fun` crashes, `with` crashes in the same way, and the lock is free. `with` runs `Fun` in the process
that called it.

Search for: lease, `monitor`.

## Run the tests

From `languages/erlang/`:

```bash
./check 04/05
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 04/05`.
