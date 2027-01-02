# Exercise 05: Back to Before

## What you're learning

Something goes wrong in the middle of a method, and an exception is thrown. What state is the object in now?

```java
void transfer(Account from, Account to, int n) {
    from.balance -= n;
    to.deposit(n);        // throws
}
```

Nobody has paid in, but somebody has paid. In C++, a method that leaves everything as it was has a name: it
gives the *strong exception guarantee*. It isn't easy to write, and each method has to do it for itself.

## Notation

In 04/09, `_:Reason:Stack` caught every crash. The first part is its class, which is `error`, `exit` or
`throw`. With all three, you can crash in the same way again, even in another process:

```erlang
Class:Reason:Stack -> erlang:raise(Class, Reason, Stack)
```

## The problem

Write a general half that gives this guarantee to every server, once and for all. Whoever writes `Handle`
doesn't have to know about it.

- If `Handle` crashes, in whatever way, then whoever asked crashes, for the same reason. It's as if they had
  called `Handle` themselves.
- For everybody else, it's as if the question had never been asked.
- A `Handle` that returns something other than `{Answer, NewState}` has made a mistake, too.

The server must be able to run for years.

## The interface

```erlang
start(State, Handle)    % a new server: a process
ask(Server, Question)   % the answer, or a crash
```

Search for: why a recursive call inside of `try` isn't a tail call.

**05/06 uses this one.**

## Run the tests

From `languages/erlang/`:

```bash
./check 05/05
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 05/05`.
