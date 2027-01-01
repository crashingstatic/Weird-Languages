# Exercise 03: Built from Joined

## What you're learning

"A list starts with [a, b]" means that you can join [a, b] with *something* and get the list. You
don't care what that something is, and `_` says so.

A lot of list code is like that. **Instead of walking the list, say how it's put together.**

## The problem

The first rule is done. Fill in the other three. Each needs one use of `joined`, and nothing else.
It's imported from your exercise 02.

- `starts_with(List, Start)`
- `ends_with(List, End)`
- `last_item(List, X)`: X is the last item.
- `neighbors(A, B, List)`: B comes right after A, somewhere in List.

## The interface

```prolog
starts_with(+List, ?Start)
ends_with(+List, ?End)
last_item(+List, ?X)
neighbors(?A, ?B, +List)
```

## Hints

- `[X]` is a list with one item.
- For the last one, split the list right before A.

## Run the tests

From `languages/prolog/`:

```bash
./check 03/03
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 03/03`.
