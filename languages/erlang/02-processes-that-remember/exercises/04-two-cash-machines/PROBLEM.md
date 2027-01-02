# Exercise 04: Two Cash Machines

## What you're learning

Everything that you've learned about threads and shared data is about one question: who else is looking at
this right now?

## The problem

A bank account with many users. In Java, it takes a lock, and everyone who touches the balance has to
remember it:

```java
class Account {
    private int balance;
    synchronized boolean take(int n) {
        if (balance < n) return false;
        balance -= n;
        return true;
    }
    void payIn(int n) { balance += n; }   // someone forgot, and the compiler doesn't mind
}
```

In Clojure and in Haskell, you put the balance into a variable with transactions (Clojure's 06/06,
Haskell's 08/06). Then nobody can forget anything.

Erlang has no locks, no transactions, and nothing that two processes could both look at. Write the
account.

There are 100 in it. Two cash machines ask for 100, at the same moment. One of them must pay out, and the
other must refuse.

## The interface

```erlang
open(Amount)         % a new account with this amount in it: a process
balance(Account)     % what's in it
pay_in(Account, N)   % ok
take(Account, N)     % ok, or refused if there's less than N in it. Then nothing happens
```

`N` is a whole number above 0. The balance is never below 0.

Search for: check-then-act race.

## Run the tests

From `languages/erlang/`:

```bash
./check 02/04
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 02/04`.
