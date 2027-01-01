# Exercise 01: Equals Is a Claim

## What you're learning

In C, `=` stores a value. In Haskell, it defines one. In Prolog, it asks a question, and if the
answer is no, the search goes back and tries something else. In Erlang, there's no search to go
back to. `=` is a claim: **these two sides are the same.** If it's wrong, the program stops on that
line.

## Notation

```erlang
{ok, Port} = {ok, 8080},        % true if Port is 8080, so from now on it is
{ok, Port} = {error, no_host}.  % can't be true, so the program stops here
```

- Atoms, variables, `_`, commas and the dot at the end look as they do in Prolog.
- `{ok, 8080}` is a **tuple**: a fixed number of values. They can be tuples, too.
- The last line of a function is its result.

## The problem

In a shop's program, an order is one big tuple. Ann bought this one for herself, and has paid:

```erlang
{order, 4711, {buyer, ann}, {ship_to, ann, {"Mill Lane 3", paris}}, {paid, card}}
```

This one is a present for Bob, and Ann hasn't paid yet:

```erlang
{order, 4712, {buyer, ann}, {ship_to, bob, {"Dock Road 8", oslo}}, {unpaid, invoice}}
```

The starter has four functions with blanks. You don't need `==`, `if` or another line.

In Prolog, `send_to` would be a single fact. Here it has two lines. Why?

## The interface

| Function | Result | When it must stop |
|----------|--------|-------------------|
| `paid_by(Order)` | How it was paid, such as `card` | It hasn't been paid |
| `own_order(Order)` | Who bought it for themselves | It's for someone else |
| `must_be(Number, Order)` | `ok` | The order has another number |
| `send_to(Name, Order)` | The same order, but it goes to Name | |

Search for: Erlang pattern matching.

## Run the tests

From `languages/erlang/`:

```bash
./check 01/01
```

Write your code in [starter.erl](starter.erl). To try it out yourself, run `./ask 01/01`.
