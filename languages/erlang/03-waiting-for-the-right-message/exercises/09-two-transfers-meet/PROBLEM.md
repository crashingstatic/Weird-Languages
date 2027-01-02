# Exercise 09: Two Transfers Meet

## What you're learning

You've moved money between two accounts three times. In Clojure's 06/06 and in Haskell's 08/06, one
transaction covered both of them. In Clojure's 06/10, you held both locks, and had to take care in which
order. Erlang has neither. Each account belongs to one process, and nothing belongs to two.

## The problem

An account has a balance and a limit, like a wallet or a prepaid card. At every moment, **its balance is at
least 0 and at most its limit.**

```erlang
Ann = account(50, 100),          % 50 in it, and never more than 100
Bob = account(80, 100),
pay(Ann, Bob, 20),               % ok
pay(Ann, Bob, 20)                % refused, because Bob's account is full
```

So both sides have a say: Ann may not have enough, and Bob may have no room. If a payment is refused,
nobody has more or less than before.

- While Ann pays Bob, Bob may pay Ann, or somebody else may pay either of them.
- Bob's process may be slow. That mustn't keep Ann from paying Cat.
- Nobody can spend the same money twice, and no money gets lost.

Who decides, and when?

## The interface

```erlang
account(Balance, Limit)   % the pid of a new account
balance(Account)          % how much is in it now
pay(From, To, Amount)     % ok or refused, once it's decided and both balances are right
```

Amounts are whole numbers above 0, and nobody pays themselves. No process crashes.

Search for: dining philosophers, two-phase commit.

## Run the tests

From `languages/erlang/`:

```bash
./check 03/09
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 03/09`.
