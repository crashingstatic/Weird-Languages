# Exercise 06: All or Nothing

## What you're learning

A list of changes, and the third one turns out to be impossible. In a database, you'd write
`ROLLBACK`. In Java, you get this far:

```java
for (Payment p : batch) {
    if (accounts.get(p.from()) < p.amount()) { /* and now? */ }
    accounts.merge(p.from(), -p.amount(), Integer::sum);
    accounts.merge(p.to(), p.amount(), Integer::sum);
}
```

## Notation

A **map** has keys and values:

```erlang
Ages = #{ann => 31, bob => 27},
#{bob := N} = Ages,             % N is 27. If there's no bob, this stops
Later = Ages#{bob := N + 1}.    % a map like Ages, but bob is 28. Stops if there's no bob
```

- A key can also be a variable that already has a value: `#{Name := N} = Ages`.
- In a pattern, you only mention the keys that you care about.
- `map_get(bob, Ages)` and `is_map_key(bob, Ages)` also work in guards.

## The problem

A bank gets payments in batches. A payment is `{From, To, Amount}`, and a batch is a list of them.
The payments of a batch are made one after the other, and money that has just arrived can be passed
on right away.

A payment is impossible if one of the two accounts doesn't exist, or if there isn't enough money in
the first one. **Then nothing of its batch happens**, and the next batch gets its turn.

```erlang
run([[{ann, bob, 30}, {bob, cat, 500}],     % Bob doesn't have 500
     [{ann, cat, 5}]],
    #{ann => 100, bob => 0, cat => 0})      % #{ann => 95, bob => 0, cat => 5}
```

Two lines above, the Java version has to answer "and now?". What's your answer?

## The interface

```erlang
run(Batches, Accounts)   % the accounts afterward. Amounts are whole numbers above 0
```

Search for: persistent data structure.

## Run the tests

From `languages/erlang/`:

```bash
./check 01/06
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/06`.
