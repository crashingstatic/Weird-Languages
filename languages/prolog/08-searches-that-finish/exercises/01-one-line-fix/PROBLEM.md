# Exercise 01: The One-Line Fix

## What you're learning

In 01/07 your rules were true, and in the wrong order they never ended. Reordering helped with a
family tree. It doesn't help on a map with a round trip, because there every order goes around
forever.

The cause is always the same: to answer a question, Prolog asks the same question again. A person
would notice. `:- table reachable/2.` makes Prolog notice, too. It keeps a table for each
question. If the same question comes up while it's still being answered, Prolog uses the answers
that are in the table so far, and it goes on until there's nothing new to add.

Then it's done, and **"no" means no**: it has looked everywhere.

## The problem

Fill in one line. The rules stay as they are, and some of them are terrible.

`same_group` is the definition from a math book: a friend is in your group, your group is also
their group, and a group of a group is one group. As a program, the second rule alone goes around
forever.

## The interface

```prolog
reachable(?From, ?To)
same_group(?A, ?B)
```

## Hints

- `:- table` wants names like `reachable/2`, and you can list several with commas in between.
- Run the test before you change anything, and see how it fails.

## Run the tests

From `languages/prolog/`:

```bash
./check 08/01
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 08/01`.
