# Exercise 09: Every Small Case

## What you're learning

You have a check that's slow and obviously right, and one that's fast, and you hope that it's
right as well. So you write a handful of examples, and think hard about what to put into them. The
case that breaks it is the one that you didn't think of, and you didn't think of it when you wrote
the code, either.

In aspect 05 of the Haskell module, you let the computer make up random examples, and when one
failed, it shrank it until it was small. **Prolog can do something simpler: try them all, the
smallest first.** Then there's nothing to shrink. And if it finds nothing, you can say exactly
what you know. (You don't need to know Haskell for this.)

## The problem

Write `counterexample(Max, Items, Fast, Slow, List)`:

- List has at most Max items, and each of them is one of Items.
- `call(Fast, List)` and `call(Slow, List)` disagree. One is true, and the other isn't.
- Shorter lists come first. There may be more on backtracking.

If there's no such list, it says no.

**A question to think about:** a random test makes a hundred lists with up to fifty items. Yours
makes every list with up to six. Name a bug that only the first would find, and one that only the
second would find. Which kind do you write more often?

## The interface

```prolog
counterexample(+Max, +Items, :Fast, :Slow, -List)
```

`shortest` comes from 04/08.

## Hints

- You've already written "shortest first", and also "at most Max".
- "Disagree" has two cases.

## Run the tests

From `languages/prolog/`:

```bash
./check 08/09
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 08/09`.

## After it passes

You didn't choose any examples, and that's why it found the ones that you wouldn't have chosen.

[.solutions/old-way.pl](.solutions/old-way.pl) has a handful of good examples: empty, one item,
two equal ones, a longer one. Most test suites look like that. When it says "no counterexample",
it means "not among these". Yours means "none with up to six items". Most bugs show in a small
case, if you try *all* the small cases, and this observation even has a name: the small scope
hypothesis.
