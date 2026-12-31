# Exercise 05: Shared Birthdays

## What you're learning

Two different variables can hold the same thing. Nothing stops Prolog from choosing Ann twice,
because you never said that it mustn't.

`dif(X, Y)` says that X and Y are different. It's not a test that happens at one moment. **It
stays in force**: if X and Y are still holes, it waits, and stops any later step that would make
them equal. So you can write it anywhere in a rule.

## The problem

Write two predicates:

- `share_birthday(A, B)`: two *different* people were born on the same day.
- `needs_two_cakes(Day)`: at least two people were born on that day.

If Ann and Bob share a birthday, so do Bob and Ann. Give both answers.

## The interface

```prolog
share_birthday(?A, ?B)
needs_two_cakes(?Day)
```

`born/2` in the starter says who was born when.

## Hints

- Write the rule without `dif` first, and ask it `share_birthday(ann, X)`.

## Run the tests

From `languages/prolog/`:

```bash
./check 01/05
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 01/05`.

## After it passes

In most languages, "not equal" is a question about two values that you already have. `dif` is a
statement about two things that you may not have yet.

[.solutions/old-way.pl](.solutions/old-way.pl) uses `\=`, which means "can't be made equal *right
now*". Between two holes that's false, since any two holes could still become equal. So the rule
gives up before it has looked at anyone. The order of the conditions suddenly matters, and one
order is wrong.
