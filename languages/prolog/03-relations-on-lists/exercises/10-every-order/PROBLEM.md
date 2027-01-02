# Exercise 10: Every Order

## What you're learning

Two threads run at the same time. Which bugs can happen depends on the order of their steps, and
you don't choose the order. A test that passes a thousand times has seen a few of the orders, and
you don't know which. Clojure's 06/04 tested your order numbers that way, with 50 threads.

But an order is just a list. **"This list is one way to mix those lists" is a relation.** So you
can ask for all of them, or ask whether a particular one could have happened.

## The problem

A thread is a list of steps. Write:

- `next_step(Threads, Step, Rest)`: Step is the first step of one of the threads, and Rest is
  what's left of all of them, in the same places.
- `every_order(Threads, Order)`: Order has all the steps of all the threads, and each thread's own
  steps are in their order.

Then use it. Several people pay money into one bank account at the same time. The program does it
in two steps, for each person. (In Clojure, `swap!` kept the two together.)

| Step | What it does |
|------|--------------|
| `read(Who)` | Who looks at the balance, and remembers it |
| `write(Who, Amount)` | The balance becomes what Who *remembers*, plus Amount |

- `balance(Order, Start, End)`: if the account has Start, and these steps happen in this order, it
  has End afterward.
- `loses_money(Threads, Start, Order)`: in this Order, the account ends up with less than Start
  and all the amounts together.

## The interface

```prolog
next_step(+Threads, ?Step, ?Rest)
every_order(+Threads, ?Order)
balance(+Order, +Start, ?End)
loses_money(+Threads, +Start, ?Order)
```

If Order is known, `every_order` should only follow the ways that fit it. You'll use `next_step`
and `every_order` again in aspect 08 and in the capstone.

## Run the tests

From `languages/prolog/`:

```bash
./check 03/10
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 03/10`.

## After it passes

You asked for every order in which money gets lost, and you got a list. If that list were empty,
it would be a proof. A stress test can never give you either.

[.solutions/old-way.pl](.solutions/old-way.pl) makes the list of all orders first, and then looks
things up in it. That's fine for two small threads. For three threads of eight steps there are
more than nine billion orders. "Could this log have happened?" then takes forever, although the
log itself says what to try at every step.
