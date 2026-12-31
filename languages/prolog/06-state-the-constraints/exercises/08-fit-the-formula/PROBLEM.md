# Exercise 08: Fit the Formula

## What you're learning

A shop gives a discount on large orders, and won't tell you how it works. You have a few receipts.
In any language you can write a function that works out a price when you know the rule.

Now the *rule* is what's missing. **So put the holes there.** The receipts are known, the function
is the same, and the question is which rules fit.

## The problem

A rule is `rule(Each, From, Off)`: one costs Each, and if you order at least From of them, you get
Off dollars off the total price. All are whole numbers: Each from 1 to 20, From from 2 to 20, and
Off from 1 to 30.

- `price(Rule, N, Price)`: N of them cost Price. N is from 1 to 20.
- `explains(Rule, Receipts)`: Rule is right for every receipt. A receipt is `N-Price`. Give every
  Rule that fits, each one once.
- `next_order(Receipts, N)`: at least two of the rules that explain the Receipts give *different*
  prices for N. So if you order N, you'll know more.

For the receipts `[1-7, 3-21, 8-46]`, there are five rules left. Which orders would help you to
find out which it is, and which would be a waste of money?

## The interface

```prolog
price(?Rule, ?N, ?Price)
explains(?Rule, +Receipts)
next_order(+Receipts, ?N)
```

## Hints

- A discount or not: that can be two rules.
- For `next_order`, you need two rules at the same time.

## Run the tests

From `languages/prolog/`:

```bash
./check 06/08
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 06/08`.

## After it passes

You wrote one function, `price`, and you ran it with a hole in a place where nobody puts holes.
Then you asked where two candidates disagree, and that's the experiment to do next. People who
study how to find programs from examples do exactly this, with much larger formulas.

[.solutions/old-way.pl](.solutions/old-way.pl) does what most of us do. It looks at the receipts,
takes the simplest rule that fits, and is happy with it. There are four more, and nothing tells
you so. "It explains all my data" isn't the same as "it's right".
