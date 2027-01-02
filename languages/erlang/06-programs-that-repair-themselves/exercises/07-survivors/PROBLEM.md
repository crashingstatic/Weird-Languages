# Exercise 07: Survivors

## What you're learning

After a crash, a process starts again with a clean state (04/04). But some state is too good to throw away.

## The problem

It's the last evening of a campaign, and a counter shows how much money has come in. For each donation, it
asks a bank for the amount. In Java, somebody has thought of crashes:

```java
Connection bank = connect();             // takes ten seconds
long total = load("total.txt");
try {
    while (true) total += bank.amount(donations.take());
} finally {
    save("total.txt", total);
}
```

Then the library that talks to the bank hangs. Java can't kill a thread, so somebody kills the whole program.
That's no exception, and no `finally` runs. To be safe, you'd save after every donation, and now each of
them waits for a disk or a database, only to keep a single number. So does everybody who only wants to see
the total, while the bank is slow.

Write a counter that keeps its total without a file. It gets two functions from somebody else:

- `Connect()` returns a connection, after a while.
- `Ask(Connection, Donation)` returns the amount. It's slow, it may crash, and it may take the whole process
  with it. After that, nobody knows what the old connection is good for. Until then, it's fine, and nobody
  wants to wait for another one.

Your promise: **if somebody was told `{ok, Total}`, their donation counts, whatever happens later. If they
were told `crashed`, it doesn't.** And everybody gets an answer.

## The interface

```erlang
start(Connect, Ask)       % a new counter: a process
add(Counter, Donation)    % {ok, Total}, with this donation. Or crashed
total(Counter)            % the total, and at once, also while the bank thinks about a donation
```

Search for: error kernel.

## Run the tests

From `languages/erlang/`:

```bash
./check 06/07
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 06/07`.
