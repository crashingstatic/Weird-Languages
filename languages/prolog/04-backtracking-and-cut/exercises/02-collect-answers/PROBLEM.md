# Exercise 02: Collect the Answers

## What you're learning

In Haskell's list monad, all the answers were in a list from the start. Here they come one at a
time, and each is gone when Prolog looks for the next. To count answers, or to compare them, you
need them all at once. **`findall(What, Question, List)` asks the question until there are no more
answers**, and puts one `What` into the list for each.

```
?- findall(Name, drink(Name, _), Names).
Names = [tea, coffee, juice].
```

If there are no answers, the list is empty. `findall` never fails.

## The problem

Fill in four rules about the menu in the starter:

- `prices(Prices)`: all prices, in the order of the menu.
- `how_many(Max, N)`: N drinks cost at most Max.
- `total_price(Total)`: the price of one of each.
- `cheapest(Name)`: the drink with the lowest price.

`length(List, N)` and `sum_list(Numbers, Sum)` come from the library, and so does
`msort(List, Sorted)`, which sorts a list from small to large. It compares pairs like `3-tea` by
their first part.

## The interface

```prolog
prices(-Prices)
how_many(+Max, -N)
total_price(-Total)
cheapest(?Name)
```

## Hints

- The question can have several conditions: `findall(X, (first(X), second(X)), List)`. The
  parentheses are needed.
- If `cheapest(tea)` says yes: what does your `findall` ask when Name is already known?

## Run the tests

From `languages/prolog/`:

```bash
./check 04/02
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 04/02`.
