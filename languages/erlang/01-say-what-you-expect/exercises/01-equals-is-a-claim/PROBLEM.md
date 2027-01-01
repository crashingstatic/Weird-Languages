# Exercise 01: Equals Is a Claim

## What you're learning

In C, `=` is an order: put this value there. In Erlang, `=` is a claim: **these two sides are the
same.** If that can be true, the program goes on. If it can't, the program stops on that line.

## Notation

```erlang
{ok, Port} = {ok, 8080},        % true if Port is 8080, so from now on it is
{ok, Port} = {error, no_host}.  % can't be true, so the program stops here
```

- `ok` and `no_host` are **atoms**: names that stand for themselves, like the constants of an
  `enum`. They start with a small letter, and nobody has to declare them.
- `Port` is a **variable**. It starts with a capital letter, gets a value once, and keeps it.
- `{ok, 8080}` is a **tuple**: a fixed number of values. They can be tuples, too.
- `_` fits anything.
- In a function, a comma ends each line but the last. That one ends with a dot, and its value is
  the result.

## The problem

In a shop's program, an order is one big tuple. Ann bought this one for herself, and has paid:

```erlang
{order, 4711, {buyer, ann}, {ship_to, ann, {"Mill Lane 3", paris}}, {paid, card}}
```

This one is a present for Bob, and Ann hasn't paid yet:

```erlang
{order, 4712, {buyer, ann}, {ship_to, bob, {"Dock Road 8", oslo}}, {unpaid, invoice}}
```

The starter has four functions. In each, one side of a claim is missing. Nothing else is: you don't
need `==`, `if` or another line.

## The interface

| Function | Result | When it must stop |
|----------|--------|-------------------|
| `city(Order)` | The city that it goes to | |
| `paid_by(Order)` | How it was paid, such as `card` | It hasn't been paid |
| `own_order(Order)` | Who bought it for themselves | It's for someone else |
| `must_be(Number, Order)` | `ok` | The order has another number |

Search for: Erlang pattern matching.

## Run the tests

From `languages/erlang/`:

```bash
./check 01/01
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/01`.
