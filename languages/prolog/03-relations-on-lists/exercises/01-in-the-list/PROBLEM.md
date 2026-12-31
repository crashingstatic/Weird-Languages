# Exercise 01: In the List

## What you're learning

`[a, b, c]` is a list. `[First|Rest]` is a list too: `First` is its first item, and `Rest` is
**the list of all the others**. So `[a, b, c] = [First|Rest]` makes First `a` and Rest `[b, c]`.
The empty list is `[]`, and it has no first item.

You've written recursion on lists before. What's new here is what you get when you're done.

## The problem

Fill in the blanks:

- `in_list(X, List)`: X is one of the items in List. It's either the first one, or it's in the
  rest.
- `second(X, List)`: X is the second item.

When the tests pass, ask the question backward in `./ask 03/01`: which lists have `x` in them?

```
?- in_list(x, List).
```

Press `;` a few times. You get every list that has an `x`, in order of where it is. Most of each
list is still open.

## The interface

```prolog
in_list(?X, ?List)
second(?X, ?List)
```

## Hints

- You can write the first two items at once: `[A, B|Rest]`.

## Run the tests

From `languages/prolog/`:

```bash
./check 03/01
```

Write your code in [starter.pl](starter.pl). To ask your own questions, run `./ask 03/01`.
